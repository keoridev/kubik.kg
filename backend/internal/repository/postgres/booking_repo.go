package postgres

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"kubik.kg/backend/internal/domain"
)

type BookingRepository struct {
	pool *pgxpool.Pool
}

func NewBookingRepository(pool *pgxpool.Pool) *BookingRepository {
	return &BookingRepository{pool: pool}
}

// bookingSelect читает booking_orders — единственную таблицу заказов — в формате кабинета водителя
const bookingSelect = `
	SELECT id, trip_id, workshop_name, contact_phone, pickup_address,
	       unit_type, units_count, selected_slot_codes, total_price_som, saved_som, pin_code,
	       payment_status,
	       CASE order_status WHEN 'booked' THEN 'confirmed' WHEN 'loaded_on_board' THEN 'loaded' ELSE order_status END,
	       loaded_at, bag_photo_url, created_at
	FROM booking_orders
`

func scanBooking(row pgx.Row) (*domain.Booking, error) {
	var b domain.Booking
	err := row.Scan(
		&b.ID, &b.TripID, &b.WorkshopName, &b.ContactPhone, &b.PickupAddress,
		&b.CargoUnitType, &b.CargoUnitsCount, &b.BookedSlotCodes, &b.TotalPriceSom, &b.SavedSom, &b.EscrowPin,
		&b.PaymentStatus, &b.Status, &b.DriverScannedAt, &b.CargoPhotoURL, &b.CreatedAt,
	)
	return &b, err
}

func (r *BookingRepository) GetByID(ctx context.Context, id uuid.UUID) (*domain.Booking, error) {
	b, err := scanBooking(r.pool.QueryRow(ctx, bookingSelect+" WHERE id = $1", id))
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrBookingNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("failed to get booking: %w", err)
	}
	return b, nil
}

func (r *BookingRepository) VerifyPinAndMarkLoaded(ctx context.Context, bookingID uuid.UUID, pin string, photoURL string) (*domain.Booking, error) {
	existing, err := r.GetByID(ctx, bookingID)
	if err != nil {
		return nil, err
	}
	if existing.EscrowPin != pin {
		return nil, domain.ErrInvalidPin
	}

	// Условие по статусу делает приемку атомарной: второй параллельный скан не пройдет
	tag, err := r.pool.Exec(ctx, `
		UPDATE booking_orders
		SET order_status = 'loaded_on_board', loaded_at = NOW(),
		    bag_photo_url = COALESCE(NULLIF($2, ''), bag_photo_url)
		WHERE id = $1 AND order_status = 'booked'
	`, bookingID, photoURL)
	if err != nil {
		return nil, fmt.Errorf("failed to update booking loaded status: %w", err)
	}
	if tag.RowsAffected() == 0 {
		return nil, domain.ErrAlreadyScanned
	}
	return r.GetByID(ctx, bookingID)
}

func (r *BookingRepository) ListByTripID(ctx context.Context, tripID string) ([]domain.Booking, error) {
	rows, err := r.pool.Query(ctx, bookingSelect+" WHERE trip_id = $1 ORDER BY created_at", tripID)
	if err != nil {
		return nil, fmt.Errorf("failed to query trip bookings: %w", err)
	}
	defer rows.Close()

	bookings := []domain.Booking{}
	for rows.Next() {
		b, err := scanBooking(rows)
		if err != nil {
			return nil, fmt.Errorf("failed to scan trip booking: %w", err)
		}
		bookings = append(bookings, *b)
	}
	return bookings, rows.Err()
}

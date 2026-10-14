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

func (r *BookingRepository) Create(ctx context.Context, tx pgx.Tx, b *domain.Booking) error {
	query := `
		INSERT INTO bookings (
			id, trip_id, workshop_name, contact_phone, pickup_address, pickup_district,
			cargo_unit_type, cargo_units_count, total_price_som, saved_som, escrow_pin,
			payment_method, payment_status, status, created_at, updated_at
		) VALUES (
			$1, $2, $3, $4, $5, $6,
			$7, $8, $9, $10, $11,
			$12, $13, $14, $15, $16
		)
	`
	_, err := tx.Exec(
		ctx,
		query,
		b.ID,
		b.TripID,
		b.WorkshopName,
		b.ContactPhone,
		b.PickupAddress,
		b.PickupDistrict,
		b.CargoUnitType,
		b.CargoUnitsCount,
		b.TotalPriceSom,
		b.SavedSom,
		b.EscrowPin,
		b.PaymentMethod,
		b.PaymentStatus,
		b.Status,
		b.CreatedAt,
		b.UpdatedAt,
	)
	if err != nil {
		return fmt.Errorf("failed to insert booking: %w", err)
	}
	return nil
}

func (r *BookingRepository) GetByID(ctx context.Context, id uuid.UUID) (*domain.Booking, error) {
	query := `
		SELECT 
			b.id, b.trip_id, b.workshop_name, b.contact_phone, b.pickup_address, b.pickup_district,
			b.cargo_unit_type, b.cargo_units_count, b.total_price_som, b.saved_som, b.escrow_pin,
			b.payment_method, b.payment_status, b.status, b.driver_scanned_at, b.cargo_photo_url,
			b.created_at, b.updated_at,
			COALESCE(ARRAY_AGG(s.slot_code) FILTER (WHERE s.slot_code IS NOT NULL), '{}') AS slot_codes
		FROM bookings b
		LEFT JOIN cargo_slots s ON s.booking_id = b.id
		WHERE b.id = $1
		GROUP BY b.id
	`
	var b domain.Booking
	err := r.pool.QueryRow(ctx, query, id).Scan(
		&b.ID,
		&b.TripID,
		&b.WorkshopName,
		&b.ContactPhone,
		&b.PickupAddress,
		&b.PickupDistrict,
		&b.CargoUnitType,
		&b.CargoUnitsCount,
		&b.TotalPriceSom,
		&b.SavedSom,
		&b.EscrowPin,
		&b.PaymentMethod,
		&b.PaymentStatus,
		&b.Status,
		&b.DriverScannedAt,
		&b.CargoPhotoURL,
		&b.CreatedAt,
		&b.UpdatedAt,
		&b.BookedSlotCodes,
	)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domain.ErrBookingNotFound
		}
		return nil, fmt.Errorf("failed to get booking: %w", err)
	}

	return &b, nil
}

func (r *BookingRepository) VerifyPinAndMarkLoaded(ctx context.Context, bookingID uuid.UUID, pin string, photoURL string) (*domain.Booking, error) {
	// First check pin and status
	existing, err := r.GetByID(ctx, bookingID)
	if err != nil {
		return nil, err
	}

	if existing.EscrowPin != pin {
		return nil, domain.ErrInvalidPin
	}

	if existing.Status == domain.BookingStatusLoaded || existing.DriverScannedAt != nil {
		return nil, domain.ErrAlreadyScanned
	}

	query := `
		UPDATE bookings
		SET status = 'loaded',
		    driver_scanned_at = NOW(),
		    cargo_photo_url = $1,
		    updated_at = NOW()
		WHERE id = $2 AND escrow_pin = $3
		RETURNING driver_scanned_at, status
	`
	err = r.pool.QueryRow(ctx, query, photoURL, bookingID, pin).Scan(&existing.DriverScannedAt, &existing.Status)
	if err != nil {
		return nil, fmt.Errorf("failed to update booking loaded status: %w", err)
	}

	existing.CargoPhotoURL = &photoURL
	return existing, nil
}

func (r *BookingRepository) ListByTripID(ctx context.Context, tripID string) ([]domain.Booking, error) {
	query := `
		SELECT 
			b.id, b.trip_id, b.workshop_name, b.contact_phone, b.pickup_address, b.pickup_district,
			b.cargo_unit_type, b.cargo_units_count, b.total_price_som, b.saved_som, b.escrow_pin,
			b.payment_method, b.payment_status, b.status, b.driver_scanned_at, b.cargo_photo_url,
			b.created_at, b.updated_at,
			COALESCE(ARRAY_AGG(s.slot_code) FILTER (WHERE s.slot_code IS NOT NULL), '{}') AS slot_codes
		FROM bookings b
		LEFT JOIN cargo_slots s ON s.booking_id = b.id
		WHERE b.trip_id = $1
		GROUP BY b.id
		ORDER BY b.created_at ASC
	`
	rows, err := r.pool.Query(ctx, query, tripID)
	if err != nil {
		return nil, fmt.Errorf("failed to query trip bookings: %w", err)
	}
	defer rows.Close()

	var bookings []domain.Booking
	for rows.Next() {
		var b domain.Booking
		err := rows.Scan(
			&b.ID,
			&b.TripID,
			&b.WorkshopName,
			&b.ContactPhone,
			&b.PickupAddress,
			&b.PickupDistrict,
			&b.CargoUnitType,
			&b.CargoUnitsCount,
			&b.TotalPriceSom,
			&b.SavedSom,
			&b.EscrowPin,
			&b.PaymentMethod,
			&b.PaymentStatus,
			&b.Status,
			&b.DriverScannedAt,
			&b.CargoPhotoURL,
			&b.CreatedAt,
			&b.UpdatedAt,
			&b.BookedSlotCodes,
		)
		if err != nil {
			return nil, fmt.Errorf("failed to scan trip booking: %w", err)
		}
		bookings = append(bookings, b)
	}

	return bookings, nil
}

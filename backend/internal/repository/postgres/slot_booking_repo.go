package postgres

import (
	"context"
	"time"
	"errors"
	"fmt"
	"math"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"kubik.kg/backend/internal/domain"
)

type SlotBookingRepository struct {
	pool *pgxpool.Pool
}

func NewSlotBookingRepository(pool *pgxpool.Pool) *SlotBookingRepository {
	return &SlotBookingRepository{pool: pool}
}

// Pool returns the underlying pgxpool.Pool for transactions
func (r *SlotBookingRepository) Pool() *pgxpool.Pool {
	return r.pool
}

// Begin starts a new database transaction
func (r *SlotBookingRepository) Begin(ctx context.Context) (pgx.Tx, error) {
	return r.pool.Begin(ctx)
}

// GetTripByID loads a BatchTrip by UUID
func (r *SlotBookingRepository) GetTripByID(ctx context.Context, tripID uuid.UUID) (*domain.BatchTrip, error) {
	query := `
		SELECT id, corridor_name, destination_hub, departure_time, driver_name, truck_plate, full_truck_price_som, status
		FROM batch_trips
		WHERE id = $1
	`
	var trip domain.BatchTrip
	err := r.pool.QueryRow(ctx, query, tripID).Scan(
		&trip.ID,
		&trip.CorridorName,
		&trip.DestinationHub,
		&trip.DepartureTime,
		&trip.DriverName,
		&trip.TruckPlate,
		&trip.FullTruckPriceSom,
		&trip.Status,
	)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domain.ErrTripNotFound
		}
		return nil, fmt.Errorf("failed to get trip %s: %w", tripID, err)
	}
	return &trip, nil
}

// GetSlotsForUpdate locks the requested slots with SELECT ... FOR UPDATE
func (r *SlotBookingRepository) GetSlotsForUpdate(
	ctx context.Context,
	tx pgx.Tx,
	tripID uuid.UUID,
	slotCodes []string,
) ([]domain.CargoSlot, error) {
	query := `
		SELECT id, trip_id, slot_code, position_label, base_price_som, status, occupied_by_workshop, unit_type, units_count
		FROM cargo_slots
		WHERE trip_id = $1 AND slot_code = ANY($2)
		FOR UPDATE
	`
	rows, err := tx.Query(ctx, query, tripID, slotCodes)
	if err != nil {
		return nil, fmt.Errorf("failed to lock slots: %w", err)
	}
	defer rows.Close()

	var slots []domain.CargoSlot
	for rows.Next() {
		var s domain.CargoSlot
		err := rows.Scan(
			&s.ID,
			&s.TripID,
			&s.SlotCode,
			&s.PositionLabel,
			&s.BasePriceSom,
			&s.Status,
			&s.OccupiedByWorkshop,
			&s.UnitType,
			&s.UnitsCount,
		)
		if err != nil {
			return nil, fmt.Errorf("failed to scan locked slot: %w", err)
		}
		slots = append(slots, s)
	}

	return slots, nil
}

// UpdateSlotsOccupied updates slots to 'occupied' status and records workshop info
func (r *SlotBookingRepository) UpdateSlotsOccupied(
	ctx context.Context,
	tx pgx.Tx,
	tripID uuid.UUID,
	slotCodes []string,
	workshopName string,
	unitType domain.CargoUnitType,
	unitsCount int,
) error {
	query := `
		UPDATE cargo_slots
		SET status = 'occupied',
		    occupied_by_workshop = $1,
		    unit_type = $2,
		    units_count = $3,
		    updated_at = NOW()
		WHERE trip_id = $4 AND slot_code = ANY($5)
	`
	tag, err := tx.Exec(ctx, query, workshopName, string(unitType), unitsCount, tripID, slotCodes)
	if err != nil {
		return fmt.Errorf("failed to mark slots occupied: %w", err)
	}
	if tag.RowsAffected() != int64(len(slotCodes)) {
		return fmt.Errorf("expected to update %d slots, but affected %d", len(slotCodes), tag.RowsAffected())
	}
	return nil
}

// CreateBookingOrder inserts a new booking order with escrow_held status
func (r *SlotBookingRepository) CreateBookingOrder(ctx context.Context, tx pgx.Tx, order *domain.BookingOrder) error {
	query := `
		INSERT INTO booking_orders (
			id, trip_id, workshop_id, workshop_name, pickup_address,
			pickup_lat, pickup_lng, pickup_location, selected_slot_codes,
			total_price_som, saved_som, payment_status, qr_code_hash, pin_code, bag_photo_url, order_status, created_at
		) VALUES (
			$1, $2, $3, $4, $5,
			$6, $7, ST_SetSRID(ST_MakePoint($7, $6), 4326), $8,
			$9, $10, $11, $12, $13, $14, $15, $16
		)
	`
	orderStatus := "booked"
	if order.OrderStatus != "" {
		orderStatus = order.OrderStatus
	}

	_, err := tx.Exec(
		ctx,
		query,
		order.ID,
		order.TripID,
		order.WorkshopID,
		order.WorkshopName,
		order.PickupAddress,
		order.PickupLat,
		order.PickupLng,
		order.SelectedSlotCodes,
		order.TotalPriceSom,
		order.SavedSom,
		string(order.PaymentStatus),
		order.QRCodeHash,
		order.PinCode,
		order.BagPhotoURL,
		orderStatus,
		order.CreatedAt,
	)
	if err != nil {
		return fmt.Errorf("failed to insert booking order: %w", err)
	}
	return nil
}

// GetSlotsByTripID returns all 6 slots for a given trip
func (r *SlotBookingRepository) GetSlotsByTripID(ctx context.Context, tripID uuid.UUID) ([]domain.CargoSlot, error) {
	query := `
		SELECT id, trip_id, slot_code, position_label, base_price_som, status, occupied_by_workshop, unit_type, units_count
		FROM cargo_slots
		WHERE trip_id = $1
		ORDER BY slot_code ASC
	`
	rows, err := r.pool.Query(ctx, query, tripID)
	if err != nil {
		return nil, fmt.Errorf("failed to query slots: %w", err)
	}
	defer rows.Close()

	var slots []domain.CargoSlot
	for rows.Next() {
		var s domain.CargoSlot
		err := rows.Scan(
			&s.ID,
			&s.TripID,
			&s.SlotCode,
			&s.PositionLabel,
			&s.BasePriceSom,
			&s.Status,
			&s.OccupiedByWorkshop,
			&s.UnitType,
			&s.UnitsCount,
		)
		if err != nil {
			return nil, fmt.Errorf("failed to scan slot: %w", err)
		}
		slots = append(slots, s)
	}

	return slots, nil
}

// GetBookingOrderByID loads a booking order by its UUID
func (r *SlotBookingRepository) GetBookingOrderByID(ctx context.Context, orderID uuid.UUID) (*domain.BookingOrder, error) {
	query := `
		SELECT id, trip_id, workshop_id, workshop_name, pickup_address,
		       pickup_lat, pickup_lng, selected_slot_codes, total_price_som,
		       saved_som, payment_status, qr_code_hash, pin_code, bag_photo_url, order_status, created_at
		FROM booking_orders
		WHERE id = $1
	`
	var o domain.BookingOrder
	var paymentStatus string
	err := r.pool.QueryRow(ctx, query, orderID).Scan(
		&o.ID,
		&o.TripID,
		&o.WorkshopID,
		&o.WorkshopName,
		&o.PickupAddress,
		&o.PickupLat,
		&o.PickupLng,
		&o.SelectedSlotCodes,
		&o.TotalPriceSom,
		&o.SavedSom,
		&paymentStatus,
		&o.QRCodeHash,
		&o.PinCode,
		&o.BagPhotoURL,
		&o.OrderStatus,
		&o.CreatedAt,
	)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domain.ErrBookingNotFound
		}
		return nil, fmt.Errorf("failed to get booking order: %w", err)
	}
	o.PaymentStatus = domain.PaymentStatus(paymentStatus)
	return &o, nil
}

// CheckinQR marks order as loaded_on_board by qr_code_hash or 4-digit pin_code
func (r *SlotBookingRepository) CheckinQR(ctx context.Context, qrOrPin string, photoURL string) (*domain.BookingOrder, error) {
	query := `
		UPDATE booking_orders
		SET order_status = 'loaded_on_board',
		    bag_photo_url = COALESCE(NULLIF($2, ''), bag_photo_url)
		WHERE (qr_code_hash = $1 OR pin_code = $1)
		RETURNING id, trip_id, workshop_id, workshop_name, pickup_address,
		          pickup_lat, pickup_lng, selected_slot_codes, total_price_som,
		          saved_som, payment_status, qr_code_hash, pin_code, bag_photo_url, order_status, created_at
	`
	var o domain.BookingOrder
	var paymentStatus string
	err := r.pool.QueryRow(ctx, query, qrOrPin, photoURL).Scan(
		&o.ID,
		&o.TripID,
		&o.WorkshopID,
		&o.WorkshopName,
		&o.PickupAddress,
		&o.PickupLat,
		&o.PickupLng,
		&o.SelectedSlotCodes,
		&o.TotalPriceSom,
		&o.SavedSom,
		&paymentStatus,
		&o.QRCodeHash,
		&o.PinCode,
		&o.BagPhotoURL,
		&o.OrderStatus,
		&o.CreatedAt,
	)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domain.ErrBookingNotFound
		}
		return nil, fmt.Errorf("failed to checkin qr: %w", err)
	}
	o.PaymentStatus = domain.PaymentStatus(paymentStatus)
	return &o, nil
}

// CompleteTripAndReleaseEscrow marks trip completed, unfreezes escrow to released_to_driver, and computes payout
func (r *SlotBookingRepository) CompleteTripAndReleaseEscrow(ctx context.Context, tripID uuid.UUID) (int, int, error) {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return 0, 0, err
	}
	defer tx.Rollback(ctx)

	// 1. Update trip status to completed
	_, err = tx.Exec(ctx, "UPDATE batch_trips SET status = 'completed', updated_at = NOW() WHERE id = $1", tripID)
	if err != nil {
		return 0, 0, fmt.Errorf("failed to mark trip completed: %w", err)
	}

	// 2. Sum total collected som & release escrow
	var totalPool int
	err = tx.QueryRow(ctx, `
		SELECT COALESCE(SUM(total_price_som), 0)
		FROM booking_orders
		WHERE trip_id = $1
	`, tripID).Scan(&totalPool)
	if err != nil {
		return 0, 0, fmt.Errorf("failed to sum total pool: %w", err)
	}

	_, err = tx.Exec(ctx, `
		UPDATE booking_orders
		SET payment_status = 'released_to_driver',
		    order_status = 'delivered'
		WHERE trip_id = $1
	`, tripID)
	if err != nil {
		return 0, 0, fmt.Errorf("failed to release escrow: %w", err)
	}

	if err := tx.Commit(ctx); err != nil {
		return 0, 0, err
	}

	// Driver payout: 85% of total pool (min 1500 if full batch)
	driverPayout := int(math.Round(float64(totalPool) * 0.85))
	if driverPayout == 0 && totalPool > 0 {
		driverPayout = totalPool
	}

	return totalPool, driverPayout, nil
}

// TripProgressSummary — рейс с подсчетом занятых слотов (например, 4/6)
type TripProgressSummary struct {
	ID                uuid.UUID `json:"id"`
	CorridorName      string    `json:"corridor_name"`
	DestinationHub    string    `json:"destination_hub"`
	DepartureTime     string    `json:"departure_time"`
	DriverName        string    `json:"driver_name"`
	TruckPlate        string    `json:"truck_plate"`
	OccupiedSlots     int       `json:"occupied_slots"`
	TotalSlots        int       `json:"total_slots"`
	Progress          string    `json:"progress"` // "4/6"
	Status            string    `json:"status"`
	FullTruckPriceSom int       `json:"full_truck_price_som"`
}

// ListLiveTripsProgress returns collecting trips with occupied slot count
func (r *SlotBookingRepository) ListLiveTripsProgress(ctx context.Context, hubFilter string) ([]TripProgressSummary, error) {
	query := `
		SELECT b.id, b.corridor_name, b.destination_hub, b.departure_time, b.driver_name, b.truck_plate, b.full_truck_price_som, b.status,
		       COUNT(CASE WHEN s.status = 'occupied' THEN 1 END) AS occupied_slots,
		       COUNT(s.id) AS total_slots
		FROM batch_trips b
		LEFT JOIN cargo_slots s ON b.id = s.trip_id
		WHERE b.status = 'collecting'
		GROUP BY b.id, b.corridor_name, b.destination_hub, b.departure_time, b.driver_name, b.truck_plate, b.full_truck_price_som, b.status
		ORDER BY b.departure_time ASC
	`
	rows, err := r.pool.Query(ctx, query)
	if err != nil {
		return nil, fmt.Errorf("failed to list trips progress: %w", err)
	}
	defer rows.Close()

	var result []TripProgressSummary
	for rows.Next() {
		var s TripProgressSummary
		var depTime time.Time
		err := rows.Scan(
			&s.ID,
			&s.CorridorName,
			&s.DestinationHub,
			&depTime,
			&s.DriverName,
			&s.TruckPlate,
			&s.FullTruckPriceSom,
			&s.Status,
			&s.OccupiedSlots,
			&s.TotalSlots,
		)
		if err != nil {
			return nil, fmt.Errorf("failed to scan trip progress: %w", err)
		}
		if s.TotalSlots == 0 {
			s.TotalSlots = 6
		}
		s.DepartureTime = depTime.Format("15:04")
		s.Progress = fmt.Sprintf("%d/%d", s.OccupiedSlots, s.TotalSlots)

		// Filter by hub if specified
		if hubFilter != "" {
			// e.g. "wb_abakanskaya" or "wb"
			if hubFilter == "wb_abakanskaya" && s.DestinationHub != "СЦ Wildberries, ул. Абаканская, 121" {
				continue
			}
		}

		result = append(result, s)
	}

	return result, nil
}

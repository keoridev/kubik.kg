package postgres

import (
	"context"
	"errors"
	"fmt"
	"math"
	"time"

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
		SELECT id, corridor_name, destination_hub, COALESCE(hub_id, ''), COALESCE(origin_lat, 0), COALESCE(origin_lng, 0),
		       departure_time, driver_name, truck_plate, full_truck_price_som, status
		FROM batch_trips
		WHERE id = $1
	`
	var trip domain.BatchTrip
	err := r.pool.QueryRow(ctx, query, tripID).Scan(
		&trip.ID,
		&trip.CorridorName,
		&trip.DestinationHub,
		&trip.HubID,
		&trip.OriginLat,
		&trip.OriginLng,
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
		ORDER BY slot_code -- единый порядок блокировок исключает deadlock
		FOR UPDATE
	`
	rows, err := tx.Query(ctx, query, tripID, slotCodes)
	if err != nil {
		return nil, fmt.Errorf("failed to lock slots: %w", err)
	}
	defer rows.Close()

	slots := []domain.CargoSlot{}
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

	return slots, rows.Err()
}

// UpdateSlotsOccupied updates slots to 'occupied' status and records workshop info
func (r *SlotBookingRepository) UpdateSlotsOccupied(
	ctx context.Context,
	tx pgx.Tx,
	tripID uuid.UUID,
	slotCodes []string,
	workshopName string,
	unitType domain.CargoUnitType,
	unitsPerSlot []int,
) error {
	query := `
		UPDATE cargo_slots AS s
		SET status = 'occupied',
		    occupied_by_workshop = $1,
		    unit_type = $2,
		    units_count = v.units,
		    updated_at = NOW()
		FROM unnest($4::text[], $5::int[]) AS v(code, units)
		WHERE s.trip_id = $3 AND s.slot_code = v.code
	`
	tag, err := tx.Exec(ctx, query, workshopName, string(unitType), tripID, slotCodes, unitsPerSlot)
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
			total_price_som, saved_som, payment_status, qr_code_hash, pin_code, bag_photo_url, order_status, created_at,
			contact_phone, unit_type, units_count
		) VALUES (
			$1, $2, $3, $4, $5,
			$6::float8, $7::float8, ST_SetSRID(ST_MakePoint($7::float8, $6::float8), 4326), $8,
			$9, $10, $11, $12, $13, $14, $15, $16,
			$17, $18, $19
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
		order.ContactPhone,
		string(order.UnitType),
		order.UnitsCount,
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

	slots := []domain.CargoSlot{}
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

	return slots, rows.Err()
}

// orderColumns и scanOrder держат список колонок заказа в одном месте
const orderColumns = `id, trip_id, workshop_id, workshop_name, contact_phone, unit_type, units_count, pickup_address,
	pickup_lat::float8, pickup_lng::float8, selected_slot_codes, total_price_som,
	saved_som, payment_status, qr_code_hash, pin_code, bag_photo_url, order_status, created_at`

func scanOrder(row pgx.Row) (*domain.BookingOrder, error) {
	var o domain.BookingOrder
	err := row.Scan(
		&o.ID, &o.TripID, &o.WorkshopID, &o.WorkshopName, &o.ContactPhone, &o.UnitType, &o.UnitsCount, &o.PickupAddress,
		&o.PickupLat, &o.PickupLng, &o.SelectedSlotCodes, &o.TotalPriceSom,
		&o.SavedSom, &o.PaymentStatus, &o.QRCodeHash, &o.PinCode, &o.BagPhotoURL, &o.OrderStatus, &o.CreatedAt,
	)
	return &o, err
}

// LockTripStatus берет разделяемую блокировку рейса: завершить его параллельно с бронированием нельзя
func (r *SlotBookingRepository) LockTripStatus(ctx context.Context, tx pgx.Tx, tripID uuid.UUID) (domain.BatchTripStatus, error) {
	var status domain.BatchTripStatus
	err := tx.QueryRow(ctx, "SELECT status FROM batch_trips WHERE id = $1 FOR SHARE", tripID).Scan(&status)
	if errors.Is(err, pgx.ErrNoRows) {
		return "", domain.ErrTripNotFound
	}
	if err != nil {
		return "", fmt.Errorf("failed to lock trip: %w", err)
	}
	return status, nil
}

// ActivePinExists сообщает, занят ли ПИН заказом, который еще не погружен
func (r *SlotBookingRepository) ActivePinExists(ctx context.Context, tx pgx.Tx, pin string) (bool, error) {
	var exists bool
	err := tx.QueryRow(ctx, "SELECT EXISTS (SELECT 1 FROM booking_orders WHERE pin_code = $1 AND order_status = 'booked')", pin).Scan(&exists)
	return exists, err
}

// CheckinQR принимает груз на борт по QR-хешу или ПИН. Меняется ровно один заказ в статусе 'booked'.
func (r *SlotBookingRepository) CheckinQR(ctx context.Context, qrOrPin string, tripID uuid.UUID, photoURL string) (*domain.BookingOrder, error) {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to begin checkin: %w", err)
	}
	defer tx.Rollback(ctx)

	rows, err := tx.Query(ctx, `
		SELECT id, order_status
		FROM booking_orders
		WHERE (qr_code_hash = $1 OR pin_code = $1)
		  AND ($2::uuid IS NULL OR trip_id = $2)
		FOR UPDATE
	`, qrOrPin, uuid.NullUUID{UUID: tripID, Valid: tripID != uuid.Nil})
	if err != nil {
		return nil, fmt.Errorf("failed to find order: %w", err)
	}
	type match struct {
		ID     uuid.UUID
		Status string
	}
	matches, err := pgx.CollectRows(rows, pgx.RowToStructByPos[match])
	if err != nil {
		return nil, fmt.Errorf("failed to read orders: %w", err)
	}

	var bookedIDs []uuid.UUID
	alreadyLoaded := false
	for _, m := range matches {
		switch m.Status {
		case "booked":
			bookedIDs = append(bookedIDs, m.ID)
		case "loaded_on_board", "delivered":
			alreadyLoaded = true
		}
	}
	switch {
	case len(bookedIDs) > 1:
		return nil, domain.ErrAmbiguousPin
	case len(bookedIDs) == 0 && alreadyLoaded:
		return nil, domain.ErrAlreadyScanned
	case len(bookedIDs) == 0:
		return nil, domain.ErrBookingNotFound
	}

	order, err := scanOrder(tx.QueryRow(ctx, `
		UPDATE booking_orders
		SET order_status = 'loaded_on_board', loaded_at = NOW(),
		    bag_photo_url = COALESCE(NULLIF($2, ''), bag_photo_url)
		WHERE id = $1
		RETURNING `+orderColumns, bookedIDs[0], photoURL))
	if err != nil {
		return nil, fmt.Errorf("failed to checkin order: %w", err)
	}
	return order, tx.Commit(ctx)
}

// CompleteTripAndReleaseEscrow завершает рейс ровно один раз. Водителю выплачиваются только
// принятые на борт заказы, непогруженные отменяются с возвратом денег цеху.
func (r *SlotBookingRepository) CompleteTripAndReleaseEscrow(ctx context.Context, tripID uuid.UUID) (int, int, error) {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return 0, 0, err
	}
	defer tx.Rollback(ctx)

	var status domain.BatchTripStatus
	err = tx.QueryRow(ctx, "SELECT status FROM batch_trips WHERE id = $1 FOR UPDATE", tripID).Scan(&status)
	if errors.Is(err, pgx.ErrNoRows) {
		return 0, 0, domain.ErrTripNotFound
	}
	if err != nil {
		return 0, 0, fmt.Errorf("failed to lock trip: %w", err)
	}
	if status == domain.TripStatusCompleted {
		return 0, 0, domain.ErrTripAlreadyClosed
	}

	var totalPool int
	err = tx.QueryRow(ctx, `
		WITH paid AS (
			UPDATE booking_orders
			SET payment_status = 'released_to_driver', order_status = 'delivered'
			WHERE trip_id = $1 AND order_status = 'loaded_on_board'
			RETURNING total_price_som
		)
		SELECT COALESCE(SUM(total_price_som), 0) FROM paid
	`, tripID).Scan(&totalPool)
	if err != nil {
		return 0, 0, fmt.Errorf("failed to release escrow: %w", err)
	}
	if totalPool == 0 {
		return 0, 0, domain.ErrNothingLoaded
	}

	if _, err = tx.Exec(ctx, `
		UPDATE booking_orders SET payment_status = 'refunded', order_status = 'cancelled'
		WHERE trip_id = $1 AND order_status = 'booked'
	`, tripID); err != nil {
		return 0, 0, fmt.Errorf("failed to refund unloaded orders: %w", err)
	}
	if _, err = tx.Exec(ctx, "UPDATE batch_trips SET status = 'completed', updated_at = NOW() WHERE id = $1", tripID); err != nil {
		return 0, 0, fmt.Errorf("failed to mark trip completed: %w", err)
	}
	if err := tx.Commit(ctx); err != nil {
		return 0, 0, err
	}

	return totalPool, int(math.Round(float64(totalPool) * 0.85)), nil
}

// ListCollectingTrips возвращает рейсы хаба, открытые для бронирования, вместе со слотами
func (r *SlotBookingRepository) ListCollectingTrips(ctx context.Context, hubID string) ([]domain.BatchTrip, error) {
	rows, err := r.pool.Query(ctx, `
		SELECT id, corridor_name, destination_hub, COALESCE(hub_id, ''), COALESCE(origin_lat, 0), COALESCE(origin_lng, 0),
		       departure_time, driver_name, truck_plate, full_truck_price_som, status
		FROM batch_trips
		WHERE status = 'collecting' AND hub_id = $1
		ORDER BY departure_time
	`, hubID)
	if err != nil {
		return nil, fmt.Errorf("failed to query collecting trips: %w", err)
	}
	defer rows.Close()

	trips := []domain.BatchTrip{}
	for rows.Next() {
		var t domain.BatchTrip
		if err := rows.Scan(&t.ID, &t.CorridorName, &t.DestinationHub, &t.HubID, &t.OriginLat, &t.OriginLng,
			&t.DepartureTime, &t.DriverName, &t.TruckPlate, &t.FullTruckPriceSom, &t.Status); err != nil {
			return nil, fmt.Errorf("failed to scan collecting trip: %w", err)
		}
		trips = append(trips, t)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	for i := range trips {
		if trips[i].Slots, err = r.GetSlotsByTripID(ctx, trips[i].ID); err != nil {
			return nil, err
		}
	}
	return trips, nil
}

// ListTripOrders возвращает неотмененные заказы рейса
func (r *SlotBookingRepository) ListTripOrders(ctx context.Context, tripID uuid.UUID) ([]domain.BookingOrder, error) {
	rows, err := r.pool.Query(ctx, "SELECT "+orderColumns+" FROM booking_orders WHERE trip_id = $1 AND order_status <> 'cancelled' ORDER BY created_at", tripID)
	if err != nil {
		return nil, fmt.Errorf("failed to query trip orders: %w", err)
	}
	defer rows.Close()

	orders := []domain.BookingOrder{}
	for rows.Next() {
		o, err := scanOrder(rows)
		if err != nil {
			return nil, fmt.Errorf("failed to scan trip order: %w", err)
		}
		orders = append(orders, *o)
	}
	return orders, rows.Err()
}

// TripProgressSummary — рейс с подсчетом занятых слотов (например, 4/6)
type TripProgressSummary struct {
	ID                uuid.UUID `json:"id"`
	CorridorName      string    `json:"corridor_name"`
	DestinationHub    string    `json:"destination_hub"`
	HubID             string    `json:"hub_id"`
	DepartureTime     string    `json:"departure_time"`
	DepartureAt       time.Time `json:"departure_at"`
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
		SELECT b.id, b.corridor_name, b.destination_hub, COALESCE(b.hub_id, ''), b.departure_time, b.driver_name, b.truck_plate, b.full_truck_price_som, b.status,
		       COUNT(CASE WHEN s.status = 'occupied' THEN 1 END) AS occupied_slots,
		       COUNT(s.id) AS total_slots
		FROM batch_trips b
		LEFT JOIN cargo_slots s ON b.id = s.trip_id
		WHERE b.status = 'collecting' AND ($1 = '' OR b.hub_id = $1)
		GROUP BY b.id
		ORDER BY b.departure_time ASC
	`
	rows, err := r.pool.Query(ctx, query, hubFilter)
	if err != nil {
		return nil, fmt.Errorf("failed to list trips progress: %w", err)
	}
	defer rows.Close()

	result := []TripProgressSummary{}
	for rows.Next() {
		var s TripProgressSummary
		var depTime time.Time
		err := rows.Scan(
			&s.ID,
			&s.CorridorName,
			&s.DestinationHub,
			&s.HubID,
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
		s.DepartureTime = depTime.In(domain.Bishkek).Format("15:04")
		s.DepartureAt = depTime
		s.Progress = fmt.Sprintf("%d/%d", s.OccupiedSlots, s.TotalSlots)

		result = append(result, s)
	}

	return result, rows.Err()
}

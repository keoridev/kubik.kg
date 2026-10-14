package postgres

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"kubik.kg/backend/internal/domain"
)

type SlotRepository struct {
	pool *pgxpool.Pool
}

func NewSlotRepository(pool *pgxpool.Pool) *SlotRepository {
	return &SlotRepository{pool: pool}
}

func (r *SlotRepository) GetByTripID(ctx context.Context, tripID string) ([]domain.CargoSlot, error) {
	uid, err := uuid.Parse(tripID)
	if err != nil {
		return nil, fmt.Errorf("invalid trip uuid: %w", err)
	}

	query := `
		SELECT id, trip_id, slot_code, position_label, base_price_som, status, occupied_by_workshop, unit_type, units_count
		FROM cargo_slots
		WHERE trip_id = $1
		ORDER BY slot_code ASC
	`
	rows, err := r.pool.Query(ctx, query, uid)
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

// GetSlotsForUpdate acquires pessimistic row-level lock (SELECT ... FOR UPDATE) on target slots inside transaction
func (r *SlotRepository) GetSlotsForUpdate(ctx context.Context, tx pgx.Tx, tripID string, slotCodes []string) ([]domain.CargoSlot, error) {
	uid, err := uuid.Parse(tripID)
	if err != nil {
		return nil, fmt.Errorf("invalid trip uuid: %w", err)
	}

	query := `
		SELECT id, trip_id, slot_code, position_label, base_price_som, status, occupied_by_workshop, unit_type, units_count
		FROM cargo_slots
		WHERE trip_id = $1 AND slot_code = ANY($2)
		FOR UPDATE
	`
	rows, err := tx.Query(ctx, query, uid, slotCodes)
	if err != nil {
		return nil, fmt.Errorf("failed to acquire row lock on slots: %w", err)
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

func (r *SlotRepository) ReserveSlots(ctx context.Context, tx pgx.Tx, bookingID uuid.UUID, tripID string, slotCodes []string, workshopName string) error {
	uid, err := uuid.Parse(tripID)
	if err != nil {
		return fmt.Errorf("invalid trip uuid: %w", err)
	}

	query := `
		UPDATE cargo_slots
		SET status = 'occupied',
		    occupied_by_workshop = $1,
		    updated_at = NOW()
		WHERE trip_id = $2 AND slot_code = ANY($3)
	`
	tag, err := tx.Exec(ctx, query, workshopName, uid, slotCodes)
	if err != nil {
		return fmt.Errorf("failed to update slot reservation: %w", err)
	}

	if tag.RowsAffected() != int64(len(slotCodes)) {
		return fmt.Errorf("expected to update %d slots, but updated %d", len(slotCodes), tag.RowsAffected())
	}

	return nil
}

func (r *SlotRepository) RecalculateOccupiedSlots(ctx context.Context, tx pgx.Tx, tripID string) (int, error) {
	uid, err := uuid.Parse(tripID)
	if err != nil {
		return 0, fmt.Errorf("invalid trip uuid: %w", err)
	}

	query := `
		SELECT COUNT(*) FROM cargo_slots WHERE trip_id = $1 AND status = 'occupied'
	`
	var occupied int
	err = tx.QueryRow(ctx, query, uid).Scan(&occupied)
	if err != nil {
		return 0, fmt.Errorf("failed to count occupied slots: %w", err)
	}
	return occupied, nil
}

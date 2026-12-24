package postgres

import (
	"context"
	"fmt"

	"github.com/google/uuid"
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

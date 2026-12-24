package postgres

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"
	"kubik.kg/backend/internal/domain"
)

type HubRepository struct {
	pool *pgxpool.Pool
}

func NewHubRepository(pool *pgxpool.Pool) *HubRepository {
	return &HubRepository{pool: pool}
}

func (r *HubRepository) ListDestinations(ctx context.Context) ([]domain.DestinationHub, error) {
	query := `
		SELECT id, name, short_name, address, hub_type,
		       COALESCE(ST_Y(location), 0) as lat,
		       COALESCE(ST_X(location), 0) as lon,
		       operating_hours, cutoff_time
		FROM destinations
		ORDER BY id ASC
	`
	rows, err := r.pool.Query(ctx, query)
	if err != nil {
		return nil, fmt.Errorf("failed to query destinations: %w", err)
	}
	defer rows.Close()

	hubs := []domain.DestinationHub{}
	for rows.Next() {
		var h domain.DestinationHub
		err := rows.Scan(
			&h.ID,
			&h.Name,
			&h.ShortName,
			&h.Address,
			&h.HubType,
			&h.Latitude,
			&h.Longitude,
			&h.OperatingHours,
			&h.CutoffTime,
		)
		if err != nil {
			return nil, fmt.Errorf("failed to scan destination: %w", err)
		}
		hubs = append(hubs, h)
	}
	return hubs, rows.Err()
}

func (r *HubRepository) ListPickupZones(ctx context.Context) ([]domain.PickupZone, error) {
	query := `
		SELECT id, name, district, estimated_minutes, active_workshops, lat, lng
		FROM pickup_zones
		ORDER BY active_workshops DESC
	`
	rows, err := r.pool.Query(ctx, query)
	if err != nil {
		return nil, fmt.Errorf("failed to query pickup zones: %w", err)
	}
	defer rows.Close()

	zones := []domain.PickupZone{}
	for rows.Next() {
		var z domain.PickupZone
		err := rows.Scan(
			&z.ID,
			&z.Name,
			&z.District,
			&z.EstimatedMinutes,
			&z.ActiveWorkshops,
			&z.Latitude,
			&z.Longitude,
		)
		if err != nil {
			return nil, fmt.Errorf("failed to scan pickup zone: %w", err)
		}
		zones = append(zones, z)
	}
	return zones, rows.Err()
}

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

type TripRepository struct {
	pool *pgxpool.Pool
}

func NewTripRepository(pool *pgxpool.Pool) *TripRepository {
	return &TripRepository{pool: pool}
}

func (r *TripRepository) GetByID(ctx context.Context, id string) (*domain.BatchTrip, error) {
	uid, err := uuid.Parse(id)
	if err != nil {
		return nil, fmt.Errorf("invalid trip uuid: %w", err)
	}

	query := `
		SELECT id, corridor_name, destination_hub, departure_time, driver_name, truck_plate, full_truck_price_som, status
		FROM batch_trips
		WHERE id = $1
	`
	var trip domain.BatchTrip
	err = r.pool.QueryRow(ctx, query, uid).Scan(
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
		return nil, fmt.Errorf("failed to get trip: %w", err)
	}

	return &trip, nil
}

func (r *TripRepository) ListLive(ctx context.Context, pickupDistrict string, hubID string) ([]domain.BatchTrip, error) {
	query := `
		SELECT id, corridor_name, destination_hub, departure_time, driver_name, truck_plate, full_truck_price_som, status
		FROM batch_trips
		WHERE status = 'collecting'
		ORDER BY departure_time ASC
	`
	rows, err := r.pool.Query(ctx, query)
	if err != nil {
		return nil, fmt.Errorf("failed to query live trips: %w", err)
	}
	defer rows.Close()

	trips := []domain.BatchTrip{}
	for rows.Next() {
		var trip domain.BatchTrip
		err := rows.Scan(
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
			return nil, fmt.Errorf("failed to scan trip: %w", err)
		}
		trips = append(trips, trip)
	}

	return trips, rows.Err()
}

func (r *TripRepository) UpdateStatus(ctx context.Context, id string, status domain.TripStatus) error {
	uid, err := uuid.Parse(id)
	if err != nil {
		return fmt.Errorf("invalid trip uuid: %w", err)
	}

	query := `
		UPDATE batch_trips
		SET status = $1, updated_at = NOW()
		WHERE id = $2
	`
	_, err = r.pool.Exec(ctx, query, status, uid)
	if err != nil {
		return fmt.Errorf("failed to update trip status: %w", err)
	}
	return nil
}

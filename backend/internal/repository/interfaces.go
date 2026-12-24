package repository

import (
	"context"

	"github.com/google/uuid"
	"kubik.kg/backend/internal/domain"
)

type TripRepository interface {
	GetByID(ctx context.Context, id string) (*domain.BatchTrip, error)
	ListLive(ctx context.Context, pickupDistrict string, hubID string) ([]domain.BatchTrip, error)
	UpdateStatus(ctx context.Context, id string, status domain.TripStatus) error
}

type SlotRepository interface {
	GetByTripID(ctx context.Context, tripID string) ([]domain.CargoSlot, error)
}

type BookingRepository interface {
	GetByID(ctx context.Context, id uuid.UUID) (*domain.Booking, error)
	VerifyPinAndMarkLoaded(ctx context.Context, bookingID uuid.UUID, pin string, photoURL string) (*domain.Booking, error)
	ListByTripID(ctx context.Context, tripID string) ([]domain.Booking, error)
}

type HubRepository interface {
	ListDestinations(ctx context.Context) ([]domain.DestinationHub, error)
	ListPickupZones(ctx context.Context) ([]domain.PickupZone, error)
}

package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"kubik.kg/backend/internal/domain"
)

type TripRepository interface {
	GetByID(ctx context.Context, id string) (*domain.BatchTrip, error)
	ListLive(ctx context.Context, pickupDistrict string, hubID string) ([]domain.BatchTrip, error)
	UpdateStatus(ctx context.Context, id string, status domain.TripStatus) error
}

type SlotRepository interface {
	GetByTripID(ctx context.Context, tripID string) ([]domain.CargoSlot, error)
	// GetSlotsForUpdate acquires pessimistic row-level lock (SELECT ... FOR UPDATE) to eliminate race conditions
	GetSlotsForUpdate(ctx context.Context, tx pgx.Tx, tripID string, slotCodes []string) ([]domain.CargoSlot, error)
	ReserveSlots(ctx context.Context, tx pgx.Tx, bookingID uuid.UUID, tripID string, slotCodes []string, workshopName string) error
	RecalculateOccupiedSlots(ctx context.Context, tx pgx.Tx, tripID string) (int, error)
}

type BookingRepository interface {
	Create(ctx context.Context, tx pgx.Tx, booking *domain.Booking) error
	GetByID(ctx context.Context, id uuid.UUID) (*domain.Booking, error)
	VerifyPinAndMarkLoaded(ctx context.Context, bookingID uuid.UUID, pin string, photoURL string) (*domain.Booking, error)
	ListByTripID(ctx context.Context, tripID string) ([]domain.Booking, error)
}

type HubRepository interface {
	ListDestinations(ctx context.Context) ([]domain.DestinationHub, error)
	ListPickupZones(ctx context.Context) ([]domain.PickupZone, error)
}

type Transactor interface {
	Begin(ctx context.Context) (pgx.Tx, error)
}

type SlotBookingRepository interface {
	Begin(ctx context.Context) (pgx.Tx, error)
	GetTripByID(ctx context.Context, tripID uuid.UUID) (*domain.BatchTrip, error)
	GetSlotsForUpdate(ctx context.Context, tx pgx.Tx, tripID uuid.UUID, slotCodes []string) ([]domain.CargoSlot, error)
	UpdateSlotsOccupied(ctx context.Context, tx pgx.Tx, tripID uuid.UUID, slotCodes []string, workshopName string, unitType domain.CargoUnitType, unitsCount int) error
	CreateBookingOrder(ctx context.Context, tx pgx.Tx, order *domain.BookingOrder) error
	GetSlotsByTripID(ctx context.Context, tripID uuid.UUID) ([]domain.CargoSlot, error)
	GetBookingOrderByID(ctx context.Context, orderID uuid.UUID) (*domain.BookingOrder, error)
}


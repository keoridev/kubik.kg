package service

import (
	"context"
	"fmt"

	"kubik.kg/backend/internal/domain"
	"kubik.kg/backend/internal/repository"
)

type TripService struct {
	tripRepo repository.TripRepository
	slotRepo repository.SlotRepository
	hubRepo  repository.HubRepository
}

func NewTripService(
	tripRepo repository.TripRepository,
	slotRepo repository.SlotRepository,
	hubRepo repository.HubRepository,
) *TripService {
	return &TripService{
		tripRepo: tripRepo,
		slotRepo: slotRepo,
		hubRepo:  hubRepo,
	}
}

type TripDetails struct {
	Trip  *domain.BatchTrip  `json:"trip"`
	Slots []domain.CargoSlot `json:"slots"`
}

func (s *TripService) ListLiveTrips(ctx context.Context, district string, hubID string) ([]domain.BatchTrip, error) {
	return s.tripRepo.ListLive(ctx, district, hubID)
}

func (s *TripService) GetTripWithSlots(ctx context.Context, tripID string) (*TripDetails, error) {
	trip, err := s.tripRepo.GetByID(ctx, tripID)
	if err != nil {
		return nil, fmt.Errorf("failed to get trip: %w", err)
	}

	slots, err := s.slotRepo.GetByTripID(ctx, tripID)
	if err != nil {
		return nil, fmt.Errorf("failed to get trip slots: %w", err)
	}

	return &TripDetails{
		Trip:  trip,
		Slots: slots,
	}, nil
}

func (s *TripService) ListDestinations(ctx context.Context) ([]domain.DestinationHub, error) {
	return s.hubRepo.ListDestinations(ctx)
}

func (s *TripService) ListPickupZones(ctx context.Context) ([]domain.PickupZone, error) {
	return s.hubRepo.ListPickupZones(ctx)
}

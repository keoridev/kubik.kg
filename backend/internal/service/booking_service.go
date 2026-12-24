package service

import (
	"context"
	"log/slog"

	"github.com/google/uuid"
	"kubik.kg/backend/internal/delivery/ws"
	"kubik.kg/backend/internal/domain"
	"kubik.kg/backend/internal/repository"
)

type BookingService struct {
	bookingRepo repository.BookingRepository
	wsHub       *ws.Hub
}

func NewBookingService(bookingRepo repository.BookingRepository, wsHub *ws.Hub) *BookingService {
	return &BookingService{bookingRepo: bookingRepo, wsHub: wsHub}
}

func (s *BookingService) GetBooking(ctx context.Context, id uuid.UUID) (*domain.Booking, error) {
	return s.bookingRepo.GetByID(ctx, id)
}

func (s *BookingService) VerifyPinAndMarkLoaded(ctx context.Context, bookingID uuid.UUID, pin string, photoURL string) (*domain.Booking, error) {
	booking, err := s.bookingRepo.VerifyPinAndMarkLoaded(ctx, bookingID, pin, photoURL)
	if err != nil {
		return nil, err
	}

	slog.Info("driver scanned booking QR with valid PIN",
		"booking_id", booking.ID,
		"trip_id", booking.TripID,
		"photo_url", photoURL,
	)

	// Broadcast driver scan event to client so customer's screen transitions to "Груз на борту"
	s.wsHub.Broadcast(&ws.EventMessage{
		Type:   ws.EventDriverScanned,
		TripID: booking.TripID.String(),
		Payload: map[string]interface{}{
			"booking_id":        booking.ID,
			"status":            booking.Status,
			"driver_scanned_at": booking.DriverScannedAt,
			"photo_url":         photoURL,
		},
	})

	return booking, nil
}

func (s *BookingService) ListTripBookings(ctx context.Context, tripID string) ([]domain.Booking, error) {
	return s.bookingRepo.ListByTripID(ctx, tripID)
}

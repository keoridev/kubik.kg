package service

import (
	"context"
	"crypto/rand"
	"fmt"
	"log/slog"
	"math/big"
	"time"

	"github.com/google/uuid"
	"kubik.kg/backend/internal/delivery/ws"
	"kubik.kg/backend/internal/domain"
	"kubik.kg/backend/internal/repository"
)

type BookingService struct {
	transactor  repository.Transactor
	bookingRepo repository.BookingRepository
	slotRepo    repository.SlotRepository
	tripRepo    repository.TripRepository
	pricing     *PricingService
	wsHub       *ws.Hub
}

func NewBookingService(
	transactor repository.Transactor,
	bookingRepo repository.BookingRepository,
	slotRepo repository.SlotRepository,
	tripRepo repository.TripRepository,
	pricing *PricingService,
	wsHub *ws.Hub,
) *BookingService {
	return &BookingService{
		transactor:  transactor,
		bookingRepo: bookingRepo,
		slotRepo:    slotRepo,
		tripRepo:    tripRepo,
		pricing:     pricing,
		wsHub:       wsHub,
	}
}

type CreateBookingParams struct {
	TripID          string               `json:"trip_id"`
	WorkshopName    string               `json:"workshop_name"`
	ContactPhone    string               `json:"contact_phone"`
	PickupAddress   string               `json:"pickup_address"`
	PickupDistrict  string               `json:"pickup_district"`
	CargoUnitType   domain.CargoUnitType `json:"cargo_unit_type"`
	CargoUnitsCount int                  `json:"cargo_units_count"`
	SlotCodes       []string             `json:"slot_codes"`
	PaymentMethod   domain.PaymentMethod `json:"payment_method"`
}

func (s *BookingService) CreateBooking(ctx context.Context, params CreateBookingParams) (*domain.Booking, error) {
	if len(params.SlotCodes) == 0 {
		return nil, domain.ErrNoSlotsSelected
	}
	if !params.CargoUnitType.IsValid() {
		return nil, domain.ErrInvalidCargoUnit
	}

	// 1. Begin Database Transaction
	tx, err := s.transactor.Begin(ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to begin transaction: %w", err)
	}
	defer tx.Rollback(ctx)

	// 2. Concurrency Safety: Lock selected slot rows with SELECT ... FOR UPDATE
	lockedSlots, err := s.slotRepo.GetSlotsForUpdate(ctx, tx, params.TripID, params.SlotCodes)
	if err != nil {
		return nil, fmt.Errorf("failed to acquire row lock on slots: %w", err)
	}

	if len(lockedSlots) != len(params.SlotCodes) {
		return nil, domain.ErrSlotNotFound
	}

	// 3. Verify that every requested slot is currently available
	for _, slot := range lockedSlots {
		if !slot.IsAvailable() {
			slog.Warn("concurrency conflict: slot already booked",
				"trip_id", params.TripID,
				"slot_code", slot.SlotCode,
				"status", slot.Status,
				"occupied_by", slot.OccupiedBy,
			)
			return nil, domain.ErrSlotAlreadyBooked
		}
	}

	// 4. Calculate dynamic pricing with volume discount
	priceCalc := s.pricing.CalculatePrice(lockedSlots)

	// 5. Generate secure 4-digit pickup PIN for Escrow validation
	pin, err := generateSecure4DigitPin()
	if err != nil {
		pin = "4829" // fallback if entropy fails
	}

	bookingID := uuid.New()
	now := time.Now()

	booking := &domain.Booking{
		ID:              bookingID,
		TripID:          params.TripID,
		WorkshopName:    params.WorkshopName,
		ContactPhone:    params.ContactPhone,
		PickupAddress:   params.PickupAddress,
		PickupDistrict:  params.PickupDistrict,
		CargoUnitType:   params.CargoUnitType,
		CargoUnitsCount: params.CargoUnitsCount,
		BookedSlotCodes: params.SlotCodes,
		TotalPriceSom:   priceCalc.TotalPriceSom,
		SavedSom:        priceCalc.SavedSom,
		EscrowPin:       pin,
		PaymentMethod:   params.PaymentMethod,
		PaymentStatus:   domain.PaymentStatusEscrowHeld,
		Status:          domain.BookingStatusConfirmed,
		CreatedAt:       now,
		UpdatedAt:       now,
	}

	// 6. Insert booking record inside transaction
	if err := s.bookingRepo.Create(ctx, tx, booking); err != nil {
		return nil, fmt.Errorf("failed to store booking: %w", err)
	}

	// 7. Update slots to occupied with workshop name and booking ID
	if err := s.slotRepo.ReserveSlots(ctx, tx, bookingID, params.TripID, params.SlotCodes, params.WorkshopName); err != nil {
		return nil, fmt.Errorf("failed to reserve slots: %w", err)
	}

	// 8. Recalculate occupied slots count on batch trip
	occupiedCount, err := s.slotRepo.RecalculateOccupiedSlots(ctx, tx, params.TripID)
	if err != nil {
		return nil, fmt.Errorf("failed to update trip slots count: %w", err)
	}

	// 9. Commit transaction atomically
	if err := tx.Commit(ctx); err != nil {
		return nil, fmt.Errorf("failed to commit slot booking transaction: %w", err)
	}

	slog.Info("booking confirmed successfully",
		"booking_id", booking.ID,
		"trip_id", booking.TripID,
		"slots", booking.BookedSlotCodes,
		"total_price", booking.TotalPriceSom,
		"pin", booking.EscrowPin,
	)

	// 10. Realtime: Broadcast updated slots to all connected WebSocket clients in this trip
	go func() {
		slots, err := s.slotRepo.GetByTripID(context.Background(), params.TripID)
		if err == nil {
			s.wsHub.Broadcast(&ws.EventMessage{
				Type:   ws.EventSlotsUpdated,
				TripID: params.TripID,
				Payload: map[string]interface{}{
					"trip_id":        params.TripID,
					"slots":          slots,
					"occupied_count": occupiedCount,
				},
			})
		}
	}()

	return booking, nil
}

func (s *BookingService) GetBooking(ctx context.Context, id uuid.UUID) (*domain.Booking, error) {
	return s.bookingRepo.GetByID(ctx, id)
}

func (s *BookingService) VerifyPinAndMarkLoaded(ctx context.Context, bookingID uuid.UUID, pin string, photoURL string) (*domain.Booking, error) {
	if photoURL == "" {
		photoURL = "https://cdn.jolkargo.kg/photos/" + bookingID.String() + ".jpg"
	}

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
		TripID: booking.TripID,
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

func generateSecure4DigitPin() (string, error) {
	max := big.NewInt(9000)
	n, err := rand.Int(rand.Reader, max)
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%04d", n.Int64()+1000), nil
}

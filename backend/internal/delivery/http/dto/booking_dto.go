package dto

import (
	"time"

	"kubik.kg/backend/internal/domain"
)

type CreateBookingRequest struct {
	TripID          string `json:"trip_id" binding:"required"`
	WorkshopName    string `json:"workshop_name" binding:"required"`
	ContactPhone    string `json:"contact_phone" binding:"required"`
	PickupAddress   string `json:"pickup_address" binding:"required"`
	PickupDistrict  string `json:"pickup_district" binding:"required"`
	CargoUnitType   string `json:"cargo_unit_type" binding:"required"` // bags, boxes, rolls
	CargoUnitsCount int    `json:"cargo_units_count" binding:"required,min=1"`
	SlotCodes       []string `json:"slot_codes" binding:"required,min=1"` // e.g. ["B1", "B2"]
	PaymentMethod   string   `json:"payment_method" binding:"required"`   // mbank, elqr
}

type BookingResponse struct {
	ID              string   `json:"id"`
	TripID          string   `json:"trip_id"`
	WorkshopName    string   `json:"workshop_name"`
	ContactPhone    string   `json:"contact_phone"`
	PickupAddress   string   `json:"pickup_address"`
	PickupDistrict  string   `json:"pickup_district"`
	CargoUnitType   string   `json:"cargo_unit_type"`
	CargoUnitsCount int      `json:"cargo_units_count"`
	BookedSlotCodes []string `json:"booked_slot_codes"`
	TotalPriceSom   int      `json:"total_price_som"`
	SavedSom        int      `json:"saved_som"`
	EscrowPin       string   `json:"escrow_pin"`
	PaymentMethod   string   `json:"payment_method"`
	PaymentStatus   string   `json:"payment_status"`
	Status          string   `json:"status"`
	DriverScannedAt *string  `json:"driver_scanned_at,omitempty"`
	CargoPhotoURL   *string  `json:"cargo_photo_url,omitempty"`
	CreatedAt       string   `json:"created_at"`
}

func FromDomainBooking(b domain.Booking) BookingResponse {
	var scannedAt *string
	if b.DriverScannedAt != nil {
		s := b.DriverScannedAt.Format(time.RFC3339)
		scannedAt = &s
	}

	return BookingResponse{
		ID:              b.ID.String(),
		TripID:          b.TripID.String(),
		WorkshopName:    b.WorkshopName,
		ContactPhone:    b.ContactPhone,
		PickupAddress:   b.PickupAddress,
		PickupDistrict:  b.PickupDistrict,
		CargoUnitType:   string(b.CargoUnitType),
		CargoUnitsCount: b.CargoUnitsCount,
		BookedSlotCodes: b.BookedSlotCodes,
		TotalPriceSom:   b.TotalPriceSom,
		SavedSom:        b.SavedSom,
		EscrowPin:       b.EscrowPin,
		PaymentMethod:   string(b.PaymentMethod),
		PaymentStatus:   string(b.PaymentStatus),
		Status:          string(b.Status),
		DriverScannedAt: scannedAt,
		CargoPhotoURL:   b.CargoPhotoURL,
		CreatedAt:       b.CreatedAt.Format(time.RFC3339),
	}
}

type ScanQRRequest struct {
	BookingID string `json:"booking_id" binding:"required"`
	Pin       string `json:"pin" binding:"required,len=4"`
	PhotoURL  string `json:"photo_url"`
}

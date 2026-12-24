package domain

import (
	"time"

	"github.com/google/uuid"
)

type PaymentMethod string

const (
	PaymentMethodMBank PaymentMethod = "mbank"
	PaymentMethodELQR  PaymentMethod = "elqr"
)

type BookingStatus string

const (
	BookingStatusConfirmed BookingStatus = "confirmed"
	BookingStatusLoaded    BookingStatus = "loaded"
	BookingStatusInTransit BookingStatus = "in_transit"
	BookingStatusDelivered BookingStatus = "delivered"
	BookingStatusCancelled BookingStatus = "cancelled"
)

// Booking — представление заказа для кабинета водителя (манифест, приемка)
type Booking struct {
	ID              uuid.UUID     `json:"id"`
	TripID          uuid.UUID     `json:"trip_id"`
	WorkshopName    string        `json:"workshop_name"`
	ContactPhone    string        `json:"contact_phone"`
	PickupAddress   string        `json:"pickup_address"`
	PickupDistrict  string        `json:"pickup_district"`
	CargoUnitType   CargoUnitType `json:"cargo_unit_type"`
	CargoUnitsCount int           `json:"cargo_units_count"`
	BookedSlotCodes []string      `json:"booked_slot_codes"`
	TotalPriceSom   int           `json:"total_price_som"`
	SavedSom        int           `json:"saved_som"`
	EscrowPin       string        `json:"escrow_pin"`
	PaymentMethod   PaymentMethod `json:"payment_method"`
	PaymentStatus   PaymentStatus `json:"payment_status"`
	Status          BookingStatus `json:"status"`
	DriverScannedAt *time.Time    `json:"driver_scanned_at,omitempty"`
	CargoPhotoURL   *string       `json:"cargo_photo_url,omitempty"`
	CreatedAt       time.Time     `json:"created_at"`
	UpdatedAt       time.Time     `json:"updated_at"`
}

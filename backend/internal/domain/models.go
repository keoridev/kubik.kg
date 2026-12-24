package domain

import (
	"time"

	"github.com/google/uuid"
)

type BatchTripStatus string

const (
	TripStatusCollecting BatchTripStatus = "collecting"
	TripStatusInTransit  BatchTripStatus = "in_transit"
	TripStatusCompleted  BatchTripStatus = "completed"
)

type CargoSlotStatus string

const (
	SlotStatusAvailable CargoSlotStatus = "available"
	SlotStatusReserved  CargoSlotStatus = "reserved"
	SlotStatusOccupied  CargoSlotStatus = "occupied"
)

type PaymentStatus string

const (
	PaymentStatusPendingELQR      PaymentStatus = "pending_elqr"
	PaymentStatusEscrowHeld       PaymentStatus = "escrow_held"
	PaymentStatusReleasedToDriver PaymentStatus = "released_to_driver"
	PaymentStatusRefunded         PaymentStatus = "refunded"
)

type CargoUnitType string

const (
	CargoUnitBags  CargoUnitType = "bags"  // Баулы / Мешки (до 4 мешков на слот)
	CargoUnitBoxes CargoUnitType = "boxes" // Коробки WB 60х40х40 (до 6 коробок на слот)
	CargoUnitRolls CargoUnitType = "rolls" // Рулоны ткани (до 10 рулонов на слот)
)

// MaxPerSlot — сколько единиц тары помещается в одну ячейку (0 — неизвестная тара)
func (c CargoUnitType) MaxPerSlot() int {
	switch c {
	case CargoUnitBags:
		return 4
	case CargoUnitBoxes:
		return 6
	case CargoUnitRolls:
		return 10
	default:
		return 0
	}
}

func (c CargoUnitType) IsValid() bool { return c.MaxPerSlot() > 0 }

// BatchTrip — Сборный рейс Hyundai Porter по коридорам Бишкека
type BatchTrip struct {
	ID                uuid.UUID       `json:"id"`
	CorridorName      string          `json:"corridor_name"`
	DestinationHub    string          `json:"destination_hub"`
	HubID             string          `json:"hub_id"`
	OriginLat         float64         `json:"origin_lat"`
	OriginLng         float64         `json:"origin_lng"`
	DepartureTime     time.Time       `json:"departure_time"`
	DriverName        string          `json:"driver_name"`
	TruckPlate        string          `json:"truck_plate"`
	FullTruckPriceSom int             `json:"full_truck_price_som"`
	Status            BatchTripStatus `json:"status"`
	Slots             []CargoSlot     `json:"slots,omitempty"`
}

// CargoSlot — Ячейка (слот) в кузове грузового Hyundai Porter (A1, A2, B1, B2, C1, C2)
type CargoSlot struct {
	ID                 uuid.UUID       `json:"id"`
	TripID             uuid.UUID       `json:"trip_id"`
	SlotCode           string          `json:"slot_code"`            // "A1", "A2", "B1", "B2", "C1", "C2"
	PositionLabel      string          `json:"position_label"`       // "У кабины", "Центр кузова", "У задних дверей - LIFO"
	BasePriceSom       int             `json:"base_price_som"`       // 450 для A/B, 500 для C
	Status             CargoSlotStatus `json:"status"`               // "available", "reserved", "occupied"
	OccupiedByWorkshop *string         `json:"occupied_by_workshop"` // название цеха
	UnitType           *CargoUnitType  `json:"unit_type"`            // "bags", "boxes", "rolls"
	UnitsCount         *int            `json:"units_count"`          // кол-во мешков/коробок
}

// BookingOrder — Заказ на бронирование ячеек кузова швейным цехом или селлером
type BookingOrder struct {
	ID                uuid.UUID     `json:"id"`
	TripID            uuid.UUID     `json:"trip_id"`
	WorkshopID        uuid.UUID     `json:"workshop_id"`
	WorkshopName      string        `json:"workshop_name"`
	ContactPhone      string        `json:"contact_phone"`
	UnitType          CargoUnitType `json:"unit_type"`
	UnitsCount        int           `json:"units_count"`
	PickupAddress     string        `json:"pickup_address"`
	PickupLat         float64       `json:"pickup_lat"`
	PickupLng         float64       `json:"pickup_lng"`
	SelectedSlotCodes []string      `json:"selected_slot_codes"`
	TotalPriceSom     int           `json:"total_price_som"`
	SavedSom          int           `json:"saved_som"`
	PaymentStatus     PaymentStatus `json:"payment_status"`
	QRCodeHash        string        `json:"qr_code_hash"`
	PinCode           string        `json:"pin_code"`
	BagPhotoURL       *string       `json:"bag_photo_url,omitempty"`
	OrderStatus       string        `json:"order_status"` // "booked", "loaded_on_board", "delivered", "cancelled"
	CreatedAt         time.Time     `json:"created_at"`
}

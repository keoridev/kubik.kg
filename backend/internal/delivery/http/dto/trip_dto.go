package dto

import (
	"kubik.kg/backend/internal/domain"
)

type BatchTripResponse struct {
	ID                string `json:"id"`
	CorridorName      string `json:"corridor_name"`
	DestinationHub    string `json:"destination_hub"`
	DepartureTime     string `json:"departure_time"` // formatted e.g. "14:30"
	DriverName        string `json:"driver_name"`
	TruckPlate        string `json:"truck_plate"`
	FullTruckPriceSom int    `json:"full_truck_price_som"`
	Status            string `json:"status"`
}

func FromDomainBatchTrip(t domain.BatchTrip) BatchTripResponse {
	return BatchTripResponse{
		ID:                t.ID.String(),
		CorridorName:      t.CorridorName,
		DestinationHub:    t.DestinationHub,
		DepartureTime:     t.DepartureTime.In(domain.Bishkek).Format("15:04"),
		DriverName:        t.DriverName,
		TruckPlate:        t.TruckPlate,
		FullTruckPriceSom: t.FullTruckPriceSom,
		Status:            string(t.Status),
	}
}

type CargoSlotResponse struct {
	ID                 string  `json:"id"`
	TripID             string  `json:"trip_id"`
	SlotCode           string  `json:"slot_code"`
	PositionLabel      string  `json:"position_label"`
	BasePriceSom       int     `json:"base_price_som"`
	Status             string  `json:"status"`
	OccupiedByWorkshop *string `json:"occupied_by_workshop,omitempty"`
	UnitType           *string `json:"unit_type,omitempty"`
	UnitsCount         *int    `json:"units_count,omitempty"`
	IsLifo             bool    `json:"is_lifo"`
}

func FromDomainCargoSlot(s domain.CargoSlot) CargoSlotResponse {
	var unitTypeStr *string
	if s.UnitType != nil {
		str := string(*s.UnitType)
		unitTypeStr = &str
	}

	return CargoSlotResponse{
		ID:                 s.ID.String(),
		TripID:             s.TripID.String(),
		SlotCode:           s.SlotCode,
		PositionLabel:      s.PositionLabel,
		BasePriceSom:       s.BasePriceSom,
		Status:             string(s.Status),
		OccupiedByWorkshop: s.OccupiedByWorkshop,
		UnitType:           unitTypeStr,
		UnitsCount:         s.UnitsCount,
		IsLifo:             s.IsLifo(),
	}
}

type TripDetailsResponse struct {
	Trip  BatchTripResponse   `json:"trip"`
	Slots []CargoSlotResponse `json:"slots"`
}

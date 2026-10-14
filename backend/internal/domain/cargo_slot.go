package domain

type SlotPosition string

const (
	SlotPositionFrontCabin SlotPosition = "front_cabin" // A1, A2
	SlotPositionCenter     SlotPosition = "center"      // B1, B2
	SlotPositionRearDoors  SlotPosition = "rear_doors"  // C1, C2 (LIFO priority)
)

func (s *CargoSlot) IsAvailable() bool {
	return s.Status == SlotStatusAvailable
}

func (s *CargoSlot) IsOccupied() bool {
	return s.Status == SlotStatusOccupied
}

func (s *CargoSlot) IsLifo() bool {
	return s.SlotCode == "C1" || s.SlotCode == "C2"
}

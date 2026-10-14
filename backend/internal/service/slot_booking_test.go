package service

import (
	"testing"

	"github.com/google/uuid"
	"kubik.kg/backend/internal/domain"
)

func TestCalculatePrice_ProgressiveDiscounts(t *testing.T) {
	svc := &SlotBookingService{}

	tests := []struct {
		name          string
		slots         []domain.CargoSlot
		wantTotal     int
		wantSaved     int
	}{
		{
			name: "1 slot A1 (450 som) - no discount",
			slots: []domain.CargoSlot{
				{SlotCode: "A1", BasePriceSom: 450},
			},
			wantTotal: 450,
			wantSaved: 850, // 1300 - 450
		},
		{
			name: "2 slots A1, B1 (450 som) - 2nd slot -50 som discount",
			slots: []domain.CargoSlot{
				{SlotCode: "A1", BasePriceSom: 450},
				{SlotCode: "B1", BasePriceSom: 450},
			},
			wantTotal: 850, // 450 + (450 - 50 = 400)
			wantSaved: 450, // 1300 - 850
		},
		{
			name: "3 slots A1 (450), B1 (450), C1 (500 LIFO) - progressive discount",
			slots: []domain.CargoSlot{
				{SlotCode: "A1", BasePriceSom: 450},
				{SlotCode: "B1", BasePriceSom: 450},
				{SlotCode: "C1", BasePriceSom: 500},
			},
			wantTotal: 1250, // 450 + 400 + (500 - 100 = 400)
			wantSaved: 50,   // 1300 - 1250
		},
		{
			name: "Floor check: slot price never drops below 300 som",
			slots: []domain.CargoSlot{
				{SlotCode: "A1", BasePriceSom: 450}, // 450 - 0 = 450
				{SlotCode: "A2", BasePriceSom: 450}, // 450 - 50 = 400
				{SlotCode: "B1", BasePriceSom: 450}, // 450 - 100 = 350
				{SlotCode: "B2", BasePriceSom: 450}, // 450 - 150 = 300
				{SlotCode: "C1", BasePriceSom: 450}, // 450 - 200 = 300 (floor applied, not 250)
			},
			wantTotal: 1800, // 450 + 400 + 350 + 300 + 300
			wantSaved: 0,    // 1300 - 1800 <= 0 -> 0
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			gotTotal, gotSaved := svc.CalculatePrice(tt.slots)
			if gotTotal != tt.wantTotal {
				t.Errorf("CalculatePrice() gotTotal = %v, want %v", gotTotal, tt.wantTotal)
			}
			if gotSaved != tt.wantSaved {
				t.Errorf("CalculatePrice() gotSaved = %v, want %v", gotSaved, tt.wantSaved)
			}
		})
	}
}

func TestValidateVolumeCapacity(t *testing.T) {
	svc := &SlotBookingService{}

	// 1 slot: max 4 bags, 6 boxes, 10 rolls
	tests := []struct {
		name       string
		unitType   domain.CargoUnitType
		unitsCount int
		slotCount  int
		wantErr    error
	}{
		{
			name:       "4 bags in 1 slot - OK",
			unitType:   domain.CargoUnitBags,
			unitsCount: 4,
			slotCount:  1,
			wantErr:    nil,
		},
		{
			name:       "5 bags in 1 slot - Exceeds capacity",
			unitType:   domain.CargoUnitBags,
			unitsCount: 5,
			slotCount:  1,
			wantErr:    domain.ErrInvalidCapacity,
		},
		{
			name:       "8 bags in 2 slots - OK",
			unitType:   domain.CargoUnitBags,
			unitsCount: 8,
			slotCount:  2,
			wantErr:    nil,
		},
		{
			name:       "6 boxes in 1 slot - OK",
			unitType:   domain.CargoUnitBoxes,
			unitsCount: 6,
			slotCount:  1,
			wantErr:    nil,
		},
		{
			name:       "7 boxes in 1 slot - Exceeds capacity",
			unitType:   domain.CargoUnitBoxes,
			unitsCount: 7,
			slotCount:  1,
			wantErr:    domain.ErrInvalidCapacity,
		},
		{
			name:       "10 rolls in 1 slot - OK",
			unitType:   domain.CargoUnitRolls,
			unitsCount: 10,
			slotCount:  1,
			wantErr:    nil,
		},
		{
			name:       "11 rolls in 1 slot - Exceeds capacity",
			unitType:   domain.CargoUnitRolls,
			unitsCount: 11,
			slotCount:  1,
			wantErr:    domain.ErrInvalidCapacity,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			err := svc.ValidateVolumeCapacity(tt.unitType, tt.unitsCount, tt.slotCount)
			if err != tt.wantErr {
				t.Errorf("ValidateVolumeCapacity() error = %v, wantErr %v", err, tt.wantErr)
			}
		})
	}
}

func TestPinCodeGeneration(t *testing.T) {
	pin, err := generateSecure4DigitPin()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if len(pin) != 4 {
		t.Fatalf("expected 4-digit PIN, got '%s'", pin)
	}
	for _, ch := range pin {
		if ch < '0' || ch > '9' {
			t.Fatalf("non-digit character in PIN: %c", ch)
		}
	}
}

func TestQRCodeHashGeneration(t *testing.T) {
	bID := uuid.New()
	tID := uuid.New()
	pin := "4829"

	hash1 := generateQRCodeHash(bID, tID, pin)
	if len(hash1) != 64 { // SHA-256 in hex
		t.Fatalf("expected 64-char hex string, got %d chars", len(hash1))
	}
}

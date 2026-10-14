package service

import (
	"context"
	"testing"
	"time"

	"github.com/google/uuid"
	"kubik.kg/backend/internal/domain"
)

func TestBatchingEngine_LIFOSortingAndSlotAssignment(t *testing.T) {
	svc := NewBatchingEngineService("") // без 2GIS ключа, используется Haversine * 1.35

	// Хаб назначения: СЦ Wildberries на ул. Абаканская, 121
	wbHub := DestinationHubInfo{
		ID:       "wb_abakanskaya",
		Name:     "СЦ Wildberries (ул. Абаканская, 121)",
		Address:  "ул. Абаканская, 121",
		Location: GeoPoint{Lat: 42.8546, Lng: 74.5612},
	}

	// 3 цеха на разном удалении от склада WB:
	// 1. Цех "Айпери" в мкр. Тунгуч (самый дальний на востоке Бишкека: ~13 км до WB)
	// 2. Цех "Бермет" в районе ТЭЦ (средняя дистанция: ~8 км до WB)
	// 3. Цех "Себат" в районе Ошского рынка / Фучика (ближайший к ул. Абаканская: ~2.5 км до WB)
	workshopFar := PickupRequest{
		ID:           uuid.New(),
		WorkshopName: "Швейный цех 'Айпери' (мкр. Тунгуч)",
		Address:      "мкр. Тунгуч, д. 45",
		Location:     GeoPoint{Lat: 42.8450, Lng: 74.6780},
		UnitType:     domain.CargoUnitBags,
		UnitsCount:   4,
		PriceSom:     450,
	}

	workshopMid := PickupRequest{
		ID:           uuid.New(),
		WorkshopName: "Швейный цех 'Бермет' (ТЭЦ)",
		Address:      "ул. Лермонтова, 1А (район ТЭЦ)",
		Location:     GeoPoint{Lat: 42.8765, Lng: 74.6345},
		UnitType:     domain.CargoUnitBags,
		UnitsCount:   4,
		PriceSom:     450,
	}

	workshopClose := PickupRequest{
		ID:           uuid.New(),
		WorkshopName: "Швейный цех 'Себат' (Ошский рынок / Фучика)",
		Address:      "ул. Фучика / Рыскулова",
		Location:     GeoPoint{Lat: 42.8680, Lng: 74.5750},
		UnitType:     domain.CargoUnitBags,
		UnitsCount:   4,
		PriceSom:     500,
	}

	// Передаем в случайном порядке
	requests := []PickupRequest{workshopMid, workshopClose, workshopFar}

	tripID := uuid.New()
	depTime := time.Date(2026, 10, 14, 14, 30, 0, 0, time.UTC)

	result, err := svc.BuildOptimizedBatch(context.Background(), tripID, depTime, wbHub, requests)
	if err != nil {
		t.Fatalf("BuildOptimizedBatch failed: %v", err)
	}

	if len(result.Waypoints) != 3 {
		t.Fatalf("expected 3 waypoints, got %d", len(result.Waypoints))
	}

	// Проверка правила LIFO:
	// 1-я остановка: самый дальний цех (Тунгуч) -> слоты у кабины (A1, A2)
	w1 := result.Waypoints[0]
	if w1.WorkshopName != workshopFar.WorkshopName {
		t.Errorf("expected 1st stop to be farthest workshop '%s', got '%s'", workshopFar.WorkshopName, w1.WorkshopName)
	}
	if w1.PositionInTruck != "У кабины (Глубина кузова)" {
		t.Errorf("expected 1st stop position to be near cabin, got '%s'", w1.PositionInTruck)
	}

	// 2-я остановка: средний цех (ТЭЦ) -> центр кузова (B1, B2)
	w2 := result.Waypoints[1]
	if w2.WorkshopName != workshopMid.WorkshopName {
		t.Errorf("expected 2nd stop to be '%s', got '%s'", workshopMid.WorkshopName, w2.WorkshopName)
	}

	// 3-я остановка: ближайший цех (Фучика) -> прямо у дверей C1, C2
	w3 := result.Waypoints[2]
	if w3.WorkshopName != workshopClose.WorkshopName {
		t.Errorf("expected 3rd stop to be closest workshop '%s', got '%s'", workshopClose.WorkshopName, w3.WorkshopName)
	}
	if w3.PositionInTruck != "У задних дверей - LIFO" {
		t.Errorf("expected 3rd stop position to be rear doors LIFO, got '%s'", w3.PositionInTruck)
	}

	// Проверка расчета выплат водителю: 85% от пула
	expectedPool := 450 + 450 + 500 // 1400
	if result.TotalPoolSom != expectedPool {
		t.Errorf("expected total pool %d, got %d", expectedPool, result.TotalPoolSom)
	}
	expectedPayout := int(float64(expectedPool) * 0.85) // 1190
	if result.DriverPayoutSom != expectedPayout {
		t.Errorf("expected driver payout %d, got %d", expectedPayout, result.DriverPayoutSom)
	}
	if result.PlatformCommissionSom != expectedPool-expectedPayout {
		t.Errorf("expected commission %d, got %d", expectedPool-expectedPayout, result.PlatformCommissionSom)
	}

	// Проверка километража и ETA
	if result.TotalDistanceKm <= 0 {
		t.Errorf("expected positive total distance, got %f", result.TotalDistanceKm)
	}
	if w2.EstimatedArrival.Before(w1.EstimatedArrival) {
		t.Errorf("w2 arrival must be after w1 arrival")
	}
}

func TestHaversineDistanceWithBishkekFactor(t *testing.T) {
	svc := NewBatchingEngineService("")

	// Восток-5 (42.875, 74.635) до ТЭЦ (42.8765, 74.6345) — дистанция около 250 метров
	p1 := GeoPoint{Lat: 42.8750, Lng: 74.6350}
	p2 := GeoPoint{Lat: 42.8765, Lng: 74.6345}

	distKm := svc.CalculateDistanceKm(p1, p2)
	if distKm <= 0 || distKm > 2.0 {
		t.Errorf("expected realistic short distance between Vostok-5 and TEC, got %f km", distKm)
	}
}

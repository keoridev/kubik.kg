package service

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"log/slog"
	"math"
	"net/http"
	"sort"
	"time"

	"github.com/google/uuid"
	"kubik.kg/backend/internal/domain"
)

// GeoPoint — географические координаты точки в WGS-84
type GeoPoint struct {
	Lat float64 `json:"lat"`
	Lng float64 `json:"lng"`
}

// PickupRequest — заявка от швейного цеха на забор мешков/груза
type PickupRequest struct {
	ID                uuid.UUID            `json:"id"`
	WorkshopName      string               `json:"workshop_name"`
	Address           string               `json:"address"`
	District          string               `json:"district"`
	Location          GeoPoint             `json:"location"`
	UnitType          domain.CargoUnitType `json:"unit_type"`
	UnitsCount        int                  `json:"units_count"`
	SelectedSlotCodes []string             `json:"selected_slot_codes"`
	SlotCount         int                  `json:"slot_count"`
	PriceSom          int                  `json:"price_som"`
}

// DestinationHubInfo — конечный логистический хаб в Бишкеке
type DestinationHubInfo struct {
	ID       string   `json:"id"`
	Name     string   `json:"name"`
	Address  string   `json:"address"`
	Location GeoPoint `json:"location"`
}

// RouteWaypoint — точка остановки Портера для погрузки/выгрузки
type RouteWaypoint struct {
	StopOrder            int       `json:"stop_order"`
	WorkshopName         string    `json:"workshop_name"`
	Address              string    `json:"address"`
	Location             GeoPoint  `json:"location"`
	DistanceToHubKm      float64   `json:"distance_to_hub_km"`
	AssignedSlotCodes    []string  `json:"assigned_slot_codes"` // LIFO: A1/A2, B1/B2, C1/C2
	PositionInTruck      string    `json:"position_in_truck"`   // "У кабины", "Центр кузова", "У задних дверей - LIFO"
	EstimatedArrival     time.Time `json:"estimated_arrival"`
	EstimatedWaitMinutes int       `json:"estimated_wait_minutes"`
	LoadingInstructions  string    `json:"loading_instructions"`
}

// BatchRouteResult — итоговый маршрут сборного рейса и финансовый расчет
type BatchRouteResult struct {
	TripID                uuid.UUID          `json:"trip_id"`
	Destination           DestinationHubInfo `json:"destination"`
	Waypoints             []RouteWaypoint    `json:"waypoints"`
	TotalDistanceKm       float64            `json:"total_distance_km"`
	EstimatedDurationMins int                `json:"estimated_duration_mins"`
	TotalPoolSom          int                `json:"total_pool_som"`
	DriverPayoutSom       int                `json:"driver_payout_som"`       // 85% от собранного пула
	PlatformCommissionSom int                `json:"platform_commission_som"` // 15% комиссия JolCargo
	DriverCommissionRate  float64            `json:"driver_commission_rate"`
	FilteredOutRequests   []PickupRequest    `json:"filtered_out_requests,omitempty"`
}

type BatchingEngineService struct {
	twoGisAPIKey string
	httpClient   *http.Client
}

const (
	EarthRadiusKm              = 6371.0
	BishkekCityRoadFactor      = 1.35 // Коэффициент извилистости и светофоров Бишкека
	AveragePorterUrbanSpeedKmh = 25.0 // Средняя скорость Hyundai Porter по Бишкеку с учетом пробок
	PickupLoadingWaitMins      = 10   // Время на погрузку мешков и фотоотчет в одном цехе
	DefaultDriverPayoutRate    = 0.85 // 85% водителю
	DefaultPlatformRate        = 0.15 // 15% платформе JolCargo
)

// Известные координаты ключевых хабов Бишкека
var KnownHubs = map[string]DestinationHubInfo{
	"fulfillment_alamedin": {
		ID:       "fulfillment_alamedin",
		Name:     "Фулфилмент CargoPool Hub Аламедин",
		Address:  "ул. Жибек Жолу / ул. Лермонтова",
		Location: GeoPoint{Lat: 42.8890, Lng: 74.6650},
	},
	"wb_abakanskaya": {
		ID:       "wb_abakanskaya",
		Name:     "СЦ Wildberries (ул. Абаканская, 121)",
		Address:  "ул. Абаканская, 121 (район Кудайберген / Фучика)",
		Location: GeoPoint{Lat: 42.8546, Lng: 74.5612},
	},
	"dordoi": {
		ID:       "dordoi",
		Name:     "Рынок Дордой (Северный Склад)",
		Address:  "Объездная трасса / ул. Кожевенная",
		Location: GeoPoint{Lat: 42.9463, Lng: 74.6295},
	},
	"madina": {
		ID:       "madina",
		Name:     "ТК Мадина (Ткани и фурнитура)",
		Address:  "ул. Шабдан Баатыра, 4/1",
		Location: GeoPoint{Lat: 42.8712, Lng: 74.6534},
	},
}

func NewBatchingEngineService(twoGisAPIKey string) *BatchingEngineService {
	return &BatchingEngineService{
		twoGisAPIKey: twoGisAPIKey,
		httpClient: &http.Client{
			Timeout: 10 * time.Second,
		},
	}
}

// BuildOptimizedBatch — расчет оптимального маршрута и LIFO-раскладки кузова
func (s *BatchingEngineService) BuildOptimizedBatch(
	ctx context.Context,
	tripID uuid.UUID,
	departureTime time.Time,
	hub DestinationHubInfo,
	requests []PickupRequest,
) (*BatchRouteResult, error) {
	if len(requests) == 0 {
		return nil, domain.ErrNoSlotsSelected
	}

	// 1. Фильтрация по вектору движения к хабу (отсекаем заявки с разворотом против шерсти)
	validRequests, filteredOut := s.FilterCorridorRequests(hub.Location, requests)
	if len(validRequests) == 0 {
		validRequests = requests // Fallback: если все отсеялись, берем базовый список
		filteredOut = nil
	}

	// 2. LIFO Сортировка:
	// Цех, находящийся ДАЛЬШЕ всего от хаба (первая точка сбора) -> грузится вглубь к кабине (A1, A2).
	// Цех на среднем расстоянии -> B1, B2.
	// Цех БЛИЖЕ всего к хабу (последняя точка перед разгрузкой) -> C1, C2 (у задних дверей).
	type candidateWithDist struct {
		req  PickupRequest
		dist float64
	}

	candidates := make([]candidateWithDist, len(validRequests))
	for i, r := range validRequests {
		d := s.CalculateDistanceKm(r.Location, hub.Location)
		candidates[i] = candidateWithDist{req: r, dist: d}
	}

	// Сортировка по УБЫВАНИЮ расстояния до хаба (самый дальний едет первым)
	sort.Slice(candidates, func(i, j int) bool {
		return candidates[i].dist > candidates[j].dist
	})

	// 3. Назначение LIFO-слотов
	// Сетка слотов: [A1, A2] -> [B1, B2] -> [C1, C2]
	slotPool := [][]string{
		{"A1", "A2"},
		{"B1", "B2"},
		{"C1", "C2"},
	}

	waypoints := make([]RouteWaypoint, len(candidates))
	currentArrivalTime := departureTime
	totalDistanceKm := 0.0
	totalPoolSom := 0

	var prevLocation *GeoPoint

	for i, c := range candidates {
		// Расчет сегмента дистанции
		var segmentDist float64
		if prevLocation == nil {
			// От базы/первой точки
			segmentDist = 1.5 // Условный подъезд до первого цеха
		} else {
			segmentDist = s.CalculateRouteDistanceKm(ctx, *prevLocation, c.req.Location)
		}
		totalDistanceKm += segmentDist
		prevLocation = &c.req.Location

		// Расчет времени движения до точки
		driveMinutes := int(math.Ceil((segmentDist / AveragePorterUrbanSpeedKmh) * 60.0))
		if driveMinutes < 5 {
			driveMinutes = 5
		}
		currentArrivalTime = currentArrivalTime.Add(time.Duration(driveMinutes) * time.Minute)

		// Назначение слотов по LIFO
		slotGroupIdx := i
		if slotGroupIdx >= len(slotPool) {
			slotGroupIdx = len(slotPool) - 1
		}
		assignedSlots := slotPool[slotGroupIdx]
		if len(c.req.SelectedSlotCodes) > 0 {
			assignedSlots = c.req.SelectedSlotCodes
		}

		positionName := "Центр кузова"
		instructions := "Разместить мешки в центре кузова"
		if slotGroupIdx == 0 {
			positionName = "У кабины (Глубина кузова)"
			instructions = "Погрузить вглубь к кабине. Разгрузка в последнюю очередь"
		} else if slotGroupIdx >= len(slotPool)-1 {
			positionName = "У задних дверей - LIFO"
			instructions = "Погрузить прямо у дверей! На складе WB выгружать первым"
		}

		waypoints[i] = RouteWaypoint{
			StopOrder:            i + 1,
			WorkshopName:         c.req.WorkshopName,
			Address:              c.req.Address,
			Location:             c.req.Location,
			DistanceToHubKm:      math.Round(c.dist*100) / 100,
			AssignedSlotCodes:    assignedSlots,
			PositionInTruck:      positionName,
			EstimatedArrival:     currentArrivalTime,
			EstimatedWaitMinutes: PickupLoadingWaitMins,
			LoadingInstructions:  instructions,
		}

		totalPoolSom += c.req.PriceSom
		// Добавляем время на погрузку перед следующим сегментом
		currentArrivalTime = currentArrivalTime.Add(time.Duration(PickupLoadingWaitMins) * time.Minute)
	}

	// Финальный перегон от последнего цеха до хаба WB
	if prevLocation != nil {
		finalLeg := s.CalculateRouteDistanceKm(ctx, *prevLocation, hub.Location)
		totalDistanceKm += finalLeg
	}

	// 4. Расчет выплат водителю и комиссии платформы
	driverPayout := int(math.Round(float64(totalPoolSom) * DefaultDriverPayoutRate))
	platformComm := totalPoolSom - driverPayout

	totalDurationMins := int(math.Ceil((totalDistanceKm/AveragePorterUrbanSpeedKmh)*60.0)) + (len(waypoints) * PickupLoadingWaitMins)

	return &BatchRouteResult{
		TripID:                tripID,
		Destination:           hub,
		Waypoints:             waypoints,
		TotalDistanceKm:       math.Round(totalDistanceKm*10) / 10,
		EstimatedDurationMins: totalDurationMins,
		TotalPoolSom:          totalPoolSom,
		DriverPayoutSom:       driverPayout,
		PlatformCommissionSom: platformComm,
		DriverCommissionRate:  DefaultDriverPayoutRate,
		FilteredOutRequests:   filteredOut,
	}, nil
}

// FilterCorridorRequests — фильтрует точки забора по направлению к хабу (One-way corridor)
// Отсекает точки, требующие разворота через встречный поток на главных артериях Бишкека
func (s *BatchingEngineService) FilterCorridorRequests(
	hubLoc GeoPoint,
	requests []PickupRequest,
) ([]PickupRequest, []PickupRequest) {
	if len(requests) <= 1 {
		return requests, nil
	}

	// Базовый азимут: от центра восточных цехов (Восток-5 / ТЭЦ: 42.875, 74.635) к хабу WB
	baseOrigin := GeoPoint{Lat: 42.8750, Lng: 74.6350}
	hubAzimuth := calculateAzimuth(baseOrigin, hubLoc)

	var valid []PickupRequest
	var filtered []PickupRequest

	for _, r := range requests {
		reqAzimuth := calculateAzimuth(r.Location, hubLoc)
		diff := math.Abs(hubAzimuth - reqAzimuth)
		if diff > 180 {
			diff = 360 - diff
		}

		// Если угол отклонения направления больше 80 градусов, то точка требует сильного встречного разворота
		if diff > 80.0 {
			slog.Info("corridor filter: request requires U-turn across Bishkek artery, skipping from batch",
				"workshop", r.WorkshopName,
				"azimuth_diff", diff,
			)
			filtered = append(filtered, r)
		} else {
			valid = append(valid, r)
		}
	}

	return valid, filtered
}

// CalculateRouteDistanceKm — расчет километража через 2GIS API либо Haversine fallback * 1.35
func (s *BatchingEngineService) CalculateRouteDistanceKm(ctx context.Context, start GeoPoint, end GeoPoint) float64 {
	if s.twoGisAPIKey != "" {
		dist, err := s.query2GISRoutingDistance(ctx, start, end)
		if err == nil && dist > 0 {
			return dist
		}
		slog.Warn("2gis routing failed, falling back to Haversine * 1.35", "error", err)
	}

	return s.CalculateDistanceKm(start, end)
}

// CalculateDistanceKm — расчет по формуле Гаверсинуса с коэффициентом дорог Бишкека 1.35
func (s *BatchingEngineService) CalculateDistanceKm(p1 GeoPoint, p2 GeoPoint) float64 {
	lat1Rad := p1.Lat * math.Pi / 180.0
	lat2Rad := p2.Lat * math.Pi / 180.0
	deltaLatRad := (p2.Lat - p1.Lat) * math.Pi / 180.0
	deltaLngRad := (p2.Lng - p1.Lng) * math.Pi / 180.0

	a := math.Sin(deltaLatRad/2.0)*math.Sin(deltaLatRad/2.0) +
		math.Cos(lat1Rad)*math.Cos(lat2Rad)*
			math.Sin(deltaLngRad/2.0)*math.Sin(deltaLngRad/2.0)

	c := 2.0 * math.Atan2(math.Sqrt(a), math.Sqrt(1.0-a))
	straightLineKm := EarthRadiusKm * c

	return straightLineKm * BishkekCityRoadFactor
}

// query2GISRoutingDistance — клиент-обертка для 2GIS Routing API (6.0.0 global)
func (s *BatchingEngineService) query2GISRoutingDistance(ctx context.Context, start GeoPoint, end GeoPoint) (float64, error) {
	url := fmt.Sprintf("https://routing.api.2gis.com/carrouting/6.0.0/global?key=%s", s.twoGisAPIKey)

	payload := map[string]interface{}{
		"points": []map[string]interface{}{
			{"type": "stop", "lat": start.Lat, "lon": start.Lng},
			{"type": "stop", "lat": end.Lat, "lon": end.Lng},
		},
		"type": "jam", // с учетом бишкекских пробок
	}

	bodyJSON, err := json.Marshal(payload)
	if err != nil {
		return 0, err
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodPost, url, bytes.NewBuffer(bodyJSON))
	if err != nil {
		return 0, err
	}
	req.Header.Set("Content-Type", "application/json")

	resp, err := s.httpClient.Do(req)
	if err != nil {
		return 0, err
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		respBytes, _ := io.ReadAll(resp.Body)
		return 0, fmt.Errorf("2gis routing api status %d: %s", resp.StatusCode, string(respBytes))
	}

	var result struct {
		Result []struct {
			TotalDistance int `json:"total_distance"` // в метрах
		} `json:"result"`
	}

	if err := json.NewDecoder(resp.Body).Decode(&result); err != nil {
		return 0, err
	}

	if len(result.Result) > 0 {
		return float64(result.Result[0].TotalDistance) / 1000.0, nil
	}

	return 0, fmt.Errorf("no route returned by 2gis")
}

// calculateAzimuth вычисляет угол направления в градусах (0° - Север, 90° - Восток, 180° - Юг, 270° - Запад)
func calculateAzimuth(from GeoPoint, to GeoPoint) float64 {
	lat1 := from.Lat * math.Pi / 180.0
	lat2 := to.Lat * math.Pi / 180.0
	dLng := (to.Lng - from.Lng) * math.Pi / 180.0

	y := math.Sin(dLng) * math.Cos(lat2)
	x := math.Cos(lat1)*math.Sin(lat2) - math.Sin(lat1)*math.Cos(lat2)*math.Cos(dLng)
	azimuthRad := math.Atan2(y, x)
	azimuthDeg := azimuthRad * 180.0 / math.Pi

	if azimuthDeg < 0 {
		azimuthDeg += 360.0
	}
	return azimuthDeg
}

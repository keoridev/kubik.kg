package service

import (
	"cmp"
	"context"
	"fmt"
	"math"
	"math/bits"
	"slices"
	"time"

	"github.com/google/uuid"
	"kubik.kg/backend/internal/domain"
)

// JolMatch подбирает попутный Porter под конкретный груз. Для каждого открытого рейса он
// вставляет цех в маршрут, считает крюк, выбирает ячейки с учетом порядка погрузки и цену.

const (
	maxDetourKm      = 6.0 // больший крюк невыгоден ни водителю, ни уже погруженным цехам
	maxSlotsPerTruck = 6
)

type matchRepository interface {
	ListCollectingTrips(ctx context.Context, hubID string) ([]domain.BatchTrip, error)
	ListTripOrders(ctx context.Context, tripID uuid.UUID) ([]domain.BookingOrder, error)
	GetTripByID(ctx context.Context, tripID uuid.UUID) (*domain.BatchTrip, error)
}

type MatchRequest struct {
	HubID      string
	Pickup     GeoPoint
	UnitType   domain.CargoUnitType
	UnitsCount int
}

type MatchOffer struct {
	TripID         uuid.UUID `json:"trip_id"`
	CorridorName   string    `json:"corridor_name"`
	DestinationHub string    `json:"destination_hub"`
	DriverName     string    `json:"driver_name"`
	TruckPlate     string    `json:"truck_plate"`
	SlotCodes      []string  `json:"slot_codes"`
	TotalPriceSom  int       `json:"total_price_som"`
	SavedSom       int       `json:"saved_som"`
	// WholeTruckCheaper честно предупреждает: такой объем выгоднее везти отдельным Porter
	WholeTruckCheaper bool      `json:"whole_truck_cheaper"`
	DetourKm          float64   `json:"detour_km"`
	DetourMinutes     int       `json:"detour_minutes"`
	StopNumber        int       `json:"stop_number"`
	PickupAt          time.Time `json:"pickup_at"`
	LoadOrderOK       bool      `json:"load_order_ok"` // груз встает без перекладывания чужих мешков
	OccupiedAfter     int       `json:"occupied_after"`
	DriverExtraSom    int       `json:"driver_extra_som"`
	Score             int       `json:"score"` // 0..100
}

type MatchResult struct {
	SlotsNeeded int          `json:"slots_needed"`
	Offers      []MatchOffer `json:"offers"`
}

type RouteStop struct {
	BookingID     uuid.UUID            `json:"booking_id"`
	PaymentStatus domain.PaymentStatus `json:"payment_status"`
	StopNumber    int                  `json:"stop_number"`
	WorkshopName  string               `json:"workshop_name"`
	Address       string               `json:"address"`
	Location      GeoPoint             `json:"location"`
	SlotCodes     []string             `json:"slot_codes"`
	UnitType      domain.CargoUnitType `json:"unit_type"`
	UnitsCount    int                  `json:"units_count"`
	OrderStatus   string               `json:"order_status"`
	PriceSom      int                  `json:"price_som"`
	ArrivalAt     time.Time            `json:"arrival_at"`
}

type TripRoute struct {
	TripID          uuid.UUID          `json:"trip_id"`
	Hub             DestinationHubInfo `json:"hub"`
	Stops           []RouteStop        `json:"stops"`
	TotalDistanceKm float64            `json:"total_distance_km"`
	HubArrivalAt    time.Time          `json:"hub_arrival_at"`
}

type MatchService struct {
	repo   matchRepository
	engine *BatchingEngineService
}

func NewMatchService(repo matchRepository, engine *BatchingEngineService) *MatchService {
	return &MatchService{repo: repo, engine: engine}
}

func (s *MatchService) Match(ctx context.Context, req MatchRequest) (*MatchResult, error) {
	hub, ok := KnownHubs[req.HubID]
	if !ok {
		return nil, domain.ErrUnknownHub
	}
	perSlot := req.UnitType.MaxPerSlot()
	if perSlot == 0 {
		return nil, domain.ErrInvalidCargoUnit
	}
	needed := (req.UnitsCount + perSlot - 1) / perSlot
	if needed < 1 || needed > maxSlotsPerTruck {
		return nil, domain.ErrInvalidCapacity
	}

	trips, err := s.repo.ListCollectingTrips(ctx, req.HubID)
	if err != nil {
		return nil, err
	}

	offers := []MatchOffer{}
	for _, trip := range trips {
		orders, err := s.repo.ListTripOrders(ctx, trip.ID)
		if err != nil {
			return nil, err
		}
		if offer, ok := s.evaluate(trip, orders, hub, req.Pickup, needed); ok {
			offers = append(offers, offer)
		}
	}
	rankOffers(offers)

	return &MatchResult{SlotsNeeded: needed, Offers: offers}, nil
}

func (s *MatchService) TripRoute(ctx context.Context, tripID uuid.UUID) (*TripRoute, error) {
	trip, err := s.repo.GetTripByID(ctx, tripID)
	if err != nil {
		return nil, err
	}
	hub, ok := KnownHubs[trip.HubID]
	if !ok {
		return nil, domain.ErrUnknownHub
	}
	orders, err := s.repo.ListTripOrders(ctx, tripID)
	if err != nil {
		return nil, err
	}

	stops := s.stopsInOrder(orders, hub.Location)
	route := &TripRoute{TripID: tripID, Hub: hub, Stops: []RouteStop{}}
	at, prev := trip.DepartureTime, tripOrigin(*trip, stops, hub)
	for i, o := range stops {
		loc := GeoPoint{Lat: o.PickupLat, Lng: o.PickupLng}
		leg := s.engine.CalculateDistanceKm(prev, loc)
		at = at.Add(driveTime(leg))
		route.TotalDistanceKm += leg
		route.Stops = append(route.Stops, RouteStop{
			BookingID: o.ID, PaymentStatus: o.PaymentStatus,
			StopNumber: i + 1, WorkshopName: o.WorkshopName, Address: o.PickupAddress, Location: loc,
			SlotCodes: o.SelectedSlotCodes, UnitType: o.UnitType, UnitsCount: o.UnitsCount,
			OrderStatus: o.OrderStatus, PriceSom: o.TotalPriceSom, ArrivalAt: at,
		})
		at, prev = at.Add(PickupLoadingWaitMins*time.Minute), loc
	}
	last := s.engine.CalculateDistanceKm(prev, hub.Location)
	route.TotalDistanceKm = round1(route.TotalDistanceKm + last)
	route.HubArrivalAt = at.Add(driveTime(last))
	return route, nil
}

func (s *MatchService) evaluate(
	trip domain.BatchTrip, orders []domain.BookingOrder, hub DestinationHubInfo, pickup GeoPoint, needed int,
) (MatchOffer, bool) {
	stops := s.stopsInOrder(orders, hub.Location)
	origin := tripOrigin(trip, stops, hub)
	path := make([]GeoPoint, len(stops))
	for i, o := range stops {
		path[i] = GeoPoint{Lat: o.PickupLat, Lng: o.PickupLng}
	}

	// Новый цех встает в маршрут по общему правилу: дальние от хаба едут первыми
	pickupDist := s.engine.CalculateDistanceKm(pickup, hub.Location)
	pos := 0
	for pos < len(path) && s.engine.CalculateDistanceKm(path[pos], hub.Location) >= pickupDist {
		pos++
	}
	// Погруженные точки уже позади, вернуться к ним Porter не может
	for i, o := range stops {
		if o.OrderStatus != "booked" {
			pos = max(pos, i+1)
		}
	}
	withPickup := slices.Insert(slices.Clone(path), pos, pickup)

	detour := max(0, s.routeKm(origin, withPickup, hub.Location)-s.routeKm(origin, path, hub.Location))
	if detour > maxDetourKm {
		return MatchOffer{}, false
	}

	slots, loadOK, ok := pickSlots(trip.Slots, stops[:pos], stops[pos:], needed)
	if !ok {
		return MatchOffer{}, false
	}
	price, saved := (&SlotBookingService{}).CalculatePrice(slots)

	at, prev := trip.DepartureTime, origin
	for i := range pos {
		at = at.Add(driveTime(s.engine.CalculateDistanceKm(prev, path[i])) + PickupLoadingWaitMins*time.Minute)
		prev = path[i]
	}
	at = at.Add(driveTime(s.engine.CalculateDistanceKm(prev, pickup)))

	occupied := 0
	for _, slot := range trip.Slots {
		if !slot.IsAvailable() {
			occupied++
		}
	}
	codes := make([]string, len(slots))
	for i, slot := range slots {
		codes[i] = slot.SlotCode
	}

	return MatchOffer{
		TripID: trip.ID, CorridorName: trip.CorridorName, DestinationHub: trip.DestinationHub,
		DriverName: trip.DriverName, TruckPlate: trip.TruckPlate,
		SlotCodes: codes, TotalPriceSom: price, SavedSom: saved, WholeTruckCheaper: price > trip.FullTruckPriceSom,
		DetourKm: round1(detour), DetourMinutes: int(math.Ceil(detour/AveragePorterUrbanSpeedKmh*60)) + PickupLoadingWaitMins,
		StopNumber: pos + 1, PickupAt: at, LoadOrderOK: loadOK, OccupiedAfter: occupied + needed,
		DriverExtraSom: int(math.Round(float64(price) * DefaultDriverPayoutRate)),
	}, true
}

// rankOffers выставляет балл и сортирует: сначала маленький крюк, правильная погрузка, ранний выезд, низкая цена
func rankOffers(offers []MatchOffer) {
	if len(offers) == 0 {
		return
	}
	cheapest, earliest := offers[0].TotalPriceSom, offers[0].PickupAt
	for _, o := range offers {
		cheapest = min(cheapest, o.TotalPriceSom)
		if o.PickupAt.Before(earliest) {
			earliest = o.PickupAt
		}
	}
	for i := range offers {
		o := &offers[i]
		score := 100 - o.DetourKm*8 - o.PickupAt.Sub(earliest).Hours()*4 - float64(o.TotalPriceSom-cheapest)/25
		if !o.LoadOrderOK {
			score -= 15
		}
		o.Score = int(math.Round(min(100, max(0, score))))
	}
	slices.SortStableFunc(offers, func(a, b MatchOffer) int {
		return cmp.Or(cmp.Compare(b.Score, a.Score), a.PickupAt.Compare(b.PickupAt))
	})
}

// pickSlots выбирает ячейки перебором всех сочетаний свободных мест (их не больше 2^6).
// Кто грузится раньше, стоит глубже: груз нельзя ставить за тем, кто сядет позже, и перед тем, кто уже сел.
func pickSlots(all []domain.CargoSlot, before, after []domain.BookingOrder, needed int) ([]domain.CargoSlot, bool, bool) {
	var free []domain.CargoSlot
	for _, slot := range all {
		if slot.IsAvailable() {
			free = append(free, slot)
		}
	}
	if needed < 1 || len(free) < needed {
		return nil, false, false
	}
	slices.SortFunc(free, func(a, b domain.CargoSlot) int { return cmp.Compare(a.SlotCode, b.SlotCode) })

	minRow, maxRow := 0, 2
	for _, o := range before {
		for _, code := range o.SelectedSlotCodes {
			minRow = max(minRow, slotRow(code))
		}
	}
	for _, o := range after {
		for _, code := range o.SelectedSlotCodes {
			maxRow = min(maxRow, slotRow(code))
		}
	}

	bestCost, bestMask, bestViolations := math.MaxInt, 0, 0
	for mask := 1; mask < 1<<len(free); mask++ {
		if bits.OnesCount(uint(mask)) != needed {
			continue
		}
		violations, price, lo, hi := 0, 0, 2, 0
		for i, slot := range free {
			if mask&(1<<i) == 0 {
				continue
			}
			row := slotRow(slot.SlotCode)
			if row < minRow || row > maxRow {
				violations++
			}
			price += slot.BasePriceSom
			lo, hi = min(lo, row), max(hi, row)
		}
		// Порядок погрузки важнее цены, цена важнее компактности
		if cost := violations*100_000 + price*10 + (hi - lo); cost < bestCost {
			bestCost, bestMask, bestViolations = cost, mask, violations
		}
	}

	picked := make([]domain.CargoSlot, 0, needed)
	for i, slot := range free {
		if bestMask&(1<<i) != 0 {
			picked = append(picked, slot)
		}
	}
	return picked, bestViolations == 0, true
}

// slotRow: A (у кабины) — 0, B — 1, C (у дверей) — 2
func slotRow(code string) int {
	if code == "" {
		return 0
	}
	return min(2, max(0, int(code[0])-'A'))
}

// stopsInOrder сортирует заказы от дальнего к ближнему; заказы без координат в маршрут не входят.
// Уже погруженные идут первыми: их Porter проехал.
func (s *MatchService) stopsInOrder(orders []domain.BookingOrder, hub GeoPoint) []domain.BookingOrder {
	stops := make([]domain.BookingOrder, 0, len(orders))
	for _, o := range orders {
		if o.PickupLat != 0 && o.PickupLng != 0 {
			stops = append(stops, o)
		}
	}
	slices.SortStableFunc(stops, func(a, b domain.BookingOrder) int {
		aBooked, bBooked := a.OrderStatus == "booked", b.OrderStatus == "booked"
		if aBooked != bBooked {
			if bBooked {
				return -1
			}
			return 1
		}
		return cmp.Compare(
			s.engine.CalculateDistanceKm(GeoPoint{Lat: b.PickupLat, Lng: b.PickupLng}, hub),
			s.engine.CalculateDistanceKm(GeoPoint{Lat: a.PickupLat, Lng: a.PickupLng}, hub),
		)
	})
	return stops
}

func tripOrigin(trip domain.BatchTrip, stops []domain.BookingOrder, hub DestinationHubInfo) GeoPoint {
	if trip.OriginLat != 0 && trip.OriginLng != 0 {
		return GeoPoint{Lat: trip.OriginLat, Lng: trip.OriginLng}
	}
	if len(stops) > 0 {
		return GeoPoint{Lat: stops[0].PickupLat, Lng: stops[0].PickupLng}
	}
	return hub.Location
}

func (s *MatchService) routeKm(origin GeoPoint, path []GeoPoint, hub GeoPoint) float64 {
	total, prev := 0.0, origin
	for _, p := range path {
		total += s.engine.CalculateDistanceKm(prev, p)
		prev = p
	}
	return total + s.engine.CalculateDistanceKm(prev, hub)
}

func driveTime(km float64) time.Duration {
	return time.Duration(math.Ceil(km/AveragePorterUrbanSpeedKmh*60)) * time.Minute
}

func round1(v float64) float64 { return math.Round(v*10) / 10 }

// ValidatePickup отсекает пустые и чужие координаты: сервис работает в Бишкеке и пригородах
func ValidatePickup(p GeoPoint) error {
	if p.Lat < 42.6 || p.Lat > 43.1 || p.Lng < 74.2 || p.Lng > 75.0 {
		return fmt.Errorf("точка забора вне зоны обслуживания (Бишкек и пригороды)")
	}
	return nil
}

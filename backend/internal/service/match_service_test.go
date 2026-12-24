package service

import (
	"context"
	"errors"
	"slices"
	"testing"
	"time"

	"github.com/google/uuid"
	"kubik.kg/backend/internal/domain"
)

type fakeMatchRepo struct {
	trips  []domain.BatchTrip
	orders map[uuid.UUID][]domain.BookingOrder
}

func (f fakeMatchRepo) ListCollectingTrips(_ context.Context, hub string) ([]domain.BatchTrip, error) {
	var out []domain.BatchTrip
	for _, t := range f.trips {
		if t.HubID == hub {
			out = append(out, t)
		}
	}
	return out, nil
}
func (f fakeMatchRepo) ListTripOrders(_ context.Context, id uuid.UUID) ([]domain.BookingOrder, error) {
	return f.orders[id], nil
}
func (f fakeMatchRepo) GetTripByID(_ context.Context, id uuid.UUID) (*domain.BatchTrip, error) {
	for _, t := range f.trips {
		if t.ID == id {
			return &t, nil
		}
	}
	return nil, domain.ErrTripNotFound
}

var (
	vostok5  = GeoPoint{Lat: 42.8712, Lng: 74.6394}
	tunguch  = GeoPoint{Lat: 42.8450, Lng: 74.6780}
	fuchik   = GeoPoint{Lat: 42.8680, Lng: 74.5750}
	depart   = time.Date(2026, 10, 14, 8, 0, 0, 0, time.UTC)
	allCodes = []string{"A1", "A2", "B1", "B2", "C1", "C2"}
)

func testTrip(origin GeoPoint, dep time.Time, taken ...string) domain.BatchTrip {
	t := domain.BatchTrip{ID: uuid.New(), HubID: "wb_abakanskaya", OriginLat: origin.Lat, OriginLng: origin.Lng,
		DepartureTime: dep, FullTruckPriceSom: 1300, Status: domain.TripStatusCollecting}
	for _, code := range allCodes {
		price := 450
		if code[0] == 'C' {
			price = 500
		}
		status := domain.SlotStatusAvailable
		if slices.Contains(taken, code) {
			status = domain.SlotStatusOccupied
		}
		t.Slots = append(t.Slots, domain.CargoSlot{SlotCode: code, BasePriceSom: price, Status: status})
	}
	return t
}

func testOrder(p GeoPoint, status string, codes ...string) domain.BookingOrder {
	return domain.BookingOrder{ID: uuid.New(), PickupLat: p.Lat, PickupLng: p.Lng, SelectedSlotCodes: codes, OrderStatus: status}
}

func match(t *testing.T, repo fakeMatchRepo, p GeoPoint, units int) *MatchResult {
	t.Helper()
	res, err := NewMatchService(repo, NewBatchingEngineService("")).Match(context.Background(),
		MatchRequest{HubID: "wb_abakanskaya", Pickup: p, UnitType: domain.CargoUnitBags, UnitsCount: units})
	if err != nil {
		t.Fatal(err)
	}
	return res
}

func TestMatch_PrefersTripOnTheWay(t *testing.T) {
	near, far := testTrip(vostok5, depart), testTrip(tunguch, depart)
	res := match(t, fakeMatchRepo{trips: []domain.BatchTrip{far, near}}, vostok5, 5)

	if res.SlotsNeeded != 2 {
		t.Fatalf("5 мешков = 2 ячейки, got %d", res.SlotsNeeded)
	}
	if len(res.Offers) == 0 || res.Offers[0].TripID != near.ID {
		t.Fatalf("первым должен быть рейс из того же района: %+v", res.Offers)
	}
	best := res.Offers[0]
	if best.DetourKm != 0 || best.TotalPriceSom != 850 || best.SavedSom != 450 {
		t.Errorf("крюк/цена/экономия: %+v", best)
	}
}

func TestMatch_RespectsLoadingOrder(t *testing.T) {
	// Дальний цех уже стоит в центре: ближний грузится после него, значит к дверям, а не за него к кабине
	trip := testTrip(vostok5, depart, "B1", "B2")
	repo := fakeMatchRepo{trips: []domain.BatchTrip{trip},
		orders: map[uuid.UUID][]domain.BookingOrder{trip.ID: {testOrder(vostok5, "booked", "B1", "B2")}}}
	best := match(t, repo, fuchik, 4).Offers[0]
	if best.SlotCodes[0] != "C1" || !best.LoadOrderOK || best.StopNumber != 2 {
		t.Errorf("ожидали C1, вторая остановка: %+v", best)
	}

	// Мест у дверей нет: предлагаем кабину, но честно помечаем, что нужна перекладка
	trip = testTrip(vostok5, depart, "B1", "B2", "C1", "C2")
	repo = fakeMatchRepo{trips: []domain.BatchTrip{trip},
		orders: map[uuid.UUID][]domain.BookingOrder{trip.ID: {testOrder(vostok5, "booked", "B1", "B2")}}}
	if best = match(t, repo, fuchik, 4).Offers[0]; best.LoadOrderOK {
		t.Errorf("погрузка за чужой груз должна быть помечена: %+v", best)
	}
}

func TestMatch_DoesNotReturnToPassedStops(t *testing.T) {
	trip := testTrip(vostok5, depart, "C1")
	repo := fakeMatchRepo{trips: []domain.BatchTrip{trip},
		orders: map[uuid.UUID][]domain.BookingOrder{trip.ID: {testOrder(fuchik, "loaded_on_board", "C1")}}}
	for _, o := range match(t, repo, vostok5, 1).Offers {
		if o.StopNumber == 1 {
			t.Errorf("нельзя встать раньше уже погруженной точки: %+v", o)
		}
	}
}

func TestMatch_SkipsFullAndFarTrips(t *testing.T) {
	full := testTrip(vostok5, depart, "A1", "A2", "B1", "B2", "C1")
	res := match(t, fakeMatchRepo{trips: []domain.BatchTrip{full}}, vostok5, 8)
	if res.Offers == nil || len(res.Offers) != 0 {
		t.Errorf("нужен пустой список, а не nil: %#v", res.Offers)
	}
	away := GeoPoint{Lat: 42.75, Lng: 74.75}
	if res = match(t, fakeMatchRepo{trips: []domain.BatchTrip{testTrip(fuchik, depart)}}, away, 1); len(res.Offers) != 0 {
		t.Errorf("крюк больше лимита должен отсеиваться: %+v", res.Offers)
	}
}

func TestMatch_WarnsWhenWholeTruckIsCheaper(t *testing.T) {
	res := match(t, fakeMatchRepo{trips: []domain.BatchTrip{testTrip(vostok5, depart)}}, vostok5, 16)
	if o := res.Offers[0]; !o.WholeTruckCheaper || o.SavedSom != 0 {
		t.Errorf("4 ячейки дороже целого Porter: %+v", o)
	}
}

func TestMatch_RejectsBadInput(t *testing.T) {
	svc := NewMatchService(fakeMatchRepo{}, NewBatchingEngineService(""))
	for name, tc := range map[string]struct {
		req  MatchRequest
		want error
	}{
		"hub":   {MatchRequest{HubID: "mars", UnitType: "bags", UnitsCount: 1}, domain.ErrUnknownHub},
		"unit":  {MatchRequest{HubID: "dordoi", UnitType: "zzz", UnitsCount: 1}, domain.ErrInvalidCargoUnit},
		"cargo": {MatchRequest{HubID: "dordoi", UnitType: "bags", UnitsCount: 25}, domain.ErrInvalidCapacity},
	} {
		if _, err := svc.Match(context.Background(), tc.req); !errors.Is(err, tc.want) {
			t.Errorf("%s: got %v, want %v", name, err, tc.want)
		}
	}
}

func TestDistributeUnits(t *testing.T) {
	if got := distributeUnits(7, 2, 4); !slices.Equal(got, []int{4, 3}) {
		t.Errorf("got %v", got)
	}
}

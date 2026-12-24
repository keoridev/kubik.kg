package http

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"sync"
	"testing"

	"kubik.kg/backend/internal/delivery/ws"
	"kubik.kg/backend/internal/repository/postgres"
	"kubik.kg/backend/internal/service"
)

const (
	tripWB     = "a0000000-0000-0000-0000-000000000001"
	tripDordoi = "a0000000-0000-0000-0000-000000000002"
)

// Тест пересоздает схему public, поэтому нужна отдельная база:
// TEST_DATABASE_URL=postgres://.../jolkargo_test go test ./...
func setupAPI(t *testing.T) http.Handler {
	t.Helper()
	dsn := os.Getenv("TEST_DATABASE_URL")
	if dsn == "" {
		t.Skip("TEST_DATABASE_URL не задан")
	}
	ctx := context.Background()
	db, err := postgres.NewDB(ctx, dsn)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(db.Close)

	var name string
	if err := db.Pool.QueryRow(ctx, "SELECT current_database()").Scan(&name); err != nil {
		t.Fatal(err)
	}
	if len(name) < 5 || name[len(name)-5:] != "_test" {
		t.Fatalf("база %q должна оканчиваться на _test: тест удаляет все таблицы", name)
	}

	sql := "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"
	// 002 дважды: миграция обязана быть идемпотентной
	for _, f := range []string{"001_init", "002_directory_and_match", "002_directory_and_match"} {
		b, err := os.ReadFile("../../../migrations/" + f + ".up.sql")
		if err != nil {
			t.Fatal(err)
		}
		sql += string(b)
	}
	if _, err := db.Pool.Exec(ctx, sql); err != nil {
		t.Fatal(err)
	}

	hub := ws.NewHub()
	go hub.Run()
	repo := postgres.NewSlotBookingRepository(db.Pool)
	slotSvc := service.NewSlotBookingService(db.Pool, repo, hub)
	bookingSvc := service.NewBookingService(postgres.NewBookingRepository(db.Pool), hub)
	tripSvc := service.NewTripService(postgres.NewTripRepository(db.Pool), postgres.NewSlotRepository(db.Pool), postgres.NewHubRepository(db.Pool))
	return NewRouter(RouterConfig{
		TripHandler:     NewTripHandler(tripSvc),
		BookingHandler:  NewBookingHandler(bookingSvc, slotSvc),
		DriverHandler:   NewDriverHandler(bookingSvc, tripSvc),
		JolCargoHandler: NewJolCargoHandler(slotSvc, repo, hub),
		MatchHandler:    NewMatchHandler(service.NewMatchService(repo, service.NewBatchingEngineService(""))),
		WSHub:           hub,
		AllowedOrigins:  "*",
	})
}

type reply struct {
	Success bool            `json:"success"`
	Data    json.RawMessage `json:"data"`
	Error   struct {
		Code string `json:"code"`
	} `json:"error"`
}

func call(t *testing.T, h http.Handler, method, path string, body any, wantStatus int) reply {
	t.Helper()
	raw, _ := json.Marshal(body)
	w := httptest.NewRecorder()
	h.ServeHTTP(w, httptest.NewRequest(method, path, bytes.NewReader(raw)))
	if w.Code != wantStatus {
		t.Fatalf("%s %s: статус %d, ждали %d: %s", method, path, w.Code, wantStatus, w.Body)
	}
	var r reply
	if err := json.Unmarshal(w.Body.Bytes(), &r); err != nil {
		t.Fatal(err)
	}
	return r
}

type m = map[string]any

func booking(trip string, units int, slots ...string) m {
	return m{"trip_id": trip, "slot_codes": slots, "unit_type": "bags", "units_count": units, "workshop_name": "Тест",
		"contact_phone": "+996 555 000 000", "pickup_coords": m{"lat": 42.8765, "lng": 74.6345}}
}

func TestAPI_FullTripLifecycle(t *testing.T) {
	h := setupAPI(t)

	for _, p := range []string{"/health", "/api/v1/destinations", "/api/v1/pickup-zones", "/api/v1/corridors",
		"/api/v1/trips/" + tripWB + "/details", "/api/v1/trips/" + tripWB + "/slots", "/api/v1/trips/" + tripWB + "/route"} {
		call(t, h, "GET", p, nil, 200)
	}

	// Фильтр по хабу
	var trips []struct {
		ID string `json:"id"`
	}
	json.Unmarshal(call(t, h, "GET", "/api/v1/trips?hub=dordoi", nil, 200).Data, &trips)
	if len(trips) != 1 || trips[0].ID != tripDordoi {
		t.Fatalf("фильтр Дордоя: %+v", trips)
	}

	// Подбор -> бронь ровно того, что предложено
	var res struct {
		Offers []service.MatchOffer `json:"offers"`
	}
	json.Unmarshal(call(t, h, "POST", "/api/v1/match", m{"hub": "wb", "unit_type": "bags", "units_count": 7,
		"pickup_coords": m{"lat": 42.8765, "lng": 74.6345}}, 200).Data, &res)
	if len(res.Offers) < 2 || res.Offers[0].TripID.String() != tripWB {
		t.Fatalf("подбор: %+v", res.Offers)
	}
	var order struct {
		ID    string `json:"booking_id"`
		Pin   string `json:"pin_code"`
		QR    string `json:"qr_code_hash"`
		Price int    `json:"total_price_som"`
	}
	json.Unmarshal(call(t, h, "POST", "/api/v1/bookings", booking(tripWB, 7, res.Offers[0].SlotCodes...), 201).Data, &order)
	if order.Price != res.Offers[0].TotalPriceSom {
		t.Fatalf("цена брони %d не равна цене подбора %d", order.Price, res.Offers[0].TotalPriceSom)
	}
	call(t, h, "POST", "/api/v1/bookings", booking(tripWB, 7, res.Offers[0].SlotCodes...), 409)
	call(t, h, "GET", "/api/v1/bookings/"+order.ID, nil, 200)

	// ПИН не попадает в манифест водителя
	manifest := call(t, h, "GET", "/api/v1/driver/trips/"+tripWB+"/manifest", nil, 200)
	if bytes.Contains(manifest.Data, []byte("escrow_pin")) || !bytes.Contains(manifest.Data, []byte("+996 555 000 000")) {
		t.Fatalf("манифест: %s", manifest.Data)
	}

	// Рано завершать; приемка; повторная приемка; завершение один раз
	complete := m{"trip_id": tripWB}
	if c := call(t, h, "POST", "/api/v1/driver/complete-trip", complete, 409).Error.Code; c != "NOTHING_LOADED" {
		t.Fatal(c)
	}
	call(t, h, "POST", "/api/v1/driver/scan", m{"booking_id": order.ID, "pin": "0000"}, 401)
	call(t, h, "POST", "/api/v1/driver/checkin-qr", m{"qr_code_hash": order.QR}, 200)
	call(t, h, "POST", "/api/v1/driver/checkin-qr", m{"pin_code": order.Pin}, 409)
	call(t, h, "POST", "/api/v1/driver/scan", m{"booking_id": order.ID, "pin": order.Pin}, 409)
	call(t, h, "POST", "/api/v1/driver/checkin-qr", m{"pin_code": "0000"}, 404)

	var payout struct {
		Pool int `json:"total_pool_som"`
	}
	json.Unmarshal(call(t, h, "POST", "/api/v1/driver/complete-trip", complete, 200).Data, &payout)
	if payout.Pool != order.Price {
		t.Fatalf("водителю платят только за погруженное: %d, ждали %d", payout.Pool, order.Price)
	}
	if c := call(t, h, "POST", "/api/v1/driver/complete-trip", complete, 409).Error.Code; c != "TRIP_ALREADY_COMPLETED" {
		t.Fatal(c)
	}
	call(t, h, "POST", "/api/v1/driver/complete-trip", m{"trip_id": "a0000000-0000-0000-0000-000000000099"}, 404)

	// Непогруженный заказ «Айпери» вернул деньги
	seed := call(t, h, "GET", "/api/v1/bookings/c0000000-0000-0000-0000-000000000001", nil, 200)
	if !bytes.Contains(seed.Data, []byte(`"payment_status":"refunded"`)) {
		t.Fatalf("возврат: %s", seed.Data)
	}
	// Закрытый рейс не бронируется
	if c := call(t, h, "POST", "/api/v1/bookings", booking(tripWB, 1, "C1"), 409).Error.Code; c != "TRIP_CLOSED" {
		t.Fatal(c)
	}
}

func TestAPI_ConcurrentBookingHasOneWinner(t *testing.T) {
	h := setupAPI(t)
	var wg sync.WaitGroup
	codes := make([]int, 20)
	for i := range codes {
		wg.Add(1)
		go func() {
			defer wg.Done()
			slots := []string{"B1", "C1"}
			if i%2 == 0 { // обратный порядок провоцирует deadlock
				slots = []string{"C1", "B1"}
			}
			raw, _ := json.Marshal(booking(tripDordoi, 8, slots...))
			w := httptest.NewRecorder()
			h.ServeHTTP(w, httptest.NewRequest("POST", "/api/v1/bookings", bytes.NewReader(raw)))
			codes[i] = w.Code
		}()
	}
	wg.Wait()
	count := map[int]int{}
	for _, c := range codes {
		count[c]++
	}
	if count[201] != 1 || count[409] != 19 {
		t.Fatalf("ждали 1x201 и 19x409: %v", count)
	}
}

func TestAPI_BadInputIsClientError(t *testing.T) {
	h := setupAPI(t)
	bad := booking(tripDordoi, 1, "A1")
	bad["unit_type"] = "zzz"
	call(t, h, "POST", "/api/v1/bookings", bad, 400)
	call(t, h, "POST", "/api/v1/bookings", booking(tripDordoi, 9, "A1", "A2"), 400)
	call(t, h, "POST", "/api/v1/bookings", booking("a0000000-0000-0000-0000-000000000099", 1, "A1"), 404)
	call(t, h, "GET", "/api/v1/driver/trips/not-a-uuid/manifest", nil, 400)
	call(t, h, "POST", "/api/v1/match", m{"hub": "wb", "unit_type": "bags", "units_count": 1}, 400)
}

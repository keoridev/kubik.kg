package ws

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/gorilla/websocket"
)

// Регрессия: несколько событий подряд склеивались в один фрейм через \n и ломали JSON.parse у клиентов
func TestEachEventIsSeparateJSONFrame(t *testing.T) {
	hub := NewHub()
	go hub.Run()
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ServeTripWS(hub, w, r, r.URL.Query().Get("trip_id"))
	}))
	defer srv.Close()

	// Пустой trip_id — подписка на все рейсы
	conn, _, err := websocket.DefaultDialer.Dial("ws"+strings.TrimPrefix(srv.URL, "http"), nil)
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()
	time.Sleep(50 * time.Millisecond) // регистрация в хабе асинхронна

	const n = 50
	for range n {
		hub.Broadcast(&EventMessage{Type: EventSlotsUpdated, TripID: "trip-1"})
	}
	conn.SetReadDeadline(time.Now().Add(3 * time.Second))
	for i := range n {
		var msg EventMessage
		if err := conn.ReadJSON(&msg); err != nil {
			t.Fatalf("событие %d: %v", i, err)
		}
	}
	// ReadJSON молча читает только первый объект фрейма, поэтому потеря проявится таймаутом выше
}

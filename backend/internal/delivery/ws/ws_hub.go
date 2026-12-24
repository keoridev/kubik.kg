package ws

import (
	"log/slog"
	"net/http"
	"time"
)

// SlotMatrixPayload — JSON с обновленной матрицей слотов A1–C2 для Flutter и React
type SlotMatrixPayload struct {
	Event         string      `json:"event"` // "SLOT_MATRIX_UPDATED", "SLOT_OCCUPIED", "CARGO_LOADED"
	TripID        string      `json:"trip_id"`
	WorkshopName  string      `json:"workshop_name,omitempty"`
	BookedSlots   []string    `json:"booked_slots,omitempty"`
	OccupiedCount int         `json:"occupied_count"`
	TotalCount    int         `json:"total_count"`
	Progress      string      `json:"progress"` // e.g. "4/6"
	Slots         interface{} `json:"slots"`
	Timestamp     time.Time   `json:"timestamp"`
}

// ServeTripWS handles the GET /ws/trips/:id connection
func ServeTripWS(hub *Hub, w http.ResponseWriter, r *http.Request, tripID string) {
	if tripID == "" {
		tripID = "all"
	}

	conn, err := upgrader.Upgrade(w, r, nil)
	if err != nil {
		slog.Error("websocket upgrade failed", "error", err, "trip_id", tripID)
		return
	}

	client := &Client{
		Hub:  hub,
		Conn: conn,
		Send: make(chan *EventMessage, 256),
	}

	sub := &Subscription{
		Client: client,
		TripID: tripID,
	}

	hub.register <- sub

	go client.WritePump()
	go client.ReadPump(tripID)

	slog.Info("ws client connected to trip room", "trip_id", tripID)
}

// BroadcastSlotMatrix broadcasts the refreshed 6-slot truck matrix to all connected clients
func (h *Hub) BroadcastSlotMatrix(tripID string, matrix SlotMatrixPayload) {
	matrix.Timestamp = time.Now().UTC()
	h.Broadcast(&EventMessage{
		Type:    EventSlotsUpdated,
		TripID:  tripID,
		Payload: matrix,
	})
}

package ws

type EventType string

const (
	EventSlotsUpdated     EventType = "SLOTS_UPDATED"
	EventBookingConfirmed EventType = "BOOKING_CONFIRMED"
	EventDriverScanned    EventType = "DRIVER_SCANNED"
	EventTripStatusChange EventType = "TRIP_STATUS_CHANGE"
)

type EventMessage struct {
	Type    EventType   `json:"type"`
	TripID  string      `json:"trip_id"`
	Payload interface{} `json:"payload"`
}

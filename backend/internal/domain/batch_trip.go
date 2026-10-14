package domain

// Trip helpers and status aliases
type TripStatus = BatchTripStatus

const (
	TripStatusGathering = TripStatusCollecting
	TripStatusOnTheWay  = TripStatusInTransit
)

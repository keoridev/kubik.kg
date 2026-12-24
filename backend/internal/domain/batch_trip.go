package domain

import "time"

// Bishkek — часовой пояс Кыргызстана (UTC+6 без перехода на летнее время)
var Bishkek = time.FixedZone("Asia/Bishkek", 6*60*60)

// Trip helpers and status aliases
type TripStatus = BatchTripStatus

const (
	TripStatusGathering = TripStatusCollecting
	TripStatusOnTheWay  = TripStatusInTransit
)

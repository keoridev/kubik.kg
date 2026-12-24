package http

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"kubik.kg/backend/internal/delivery/http/dto"
	"kubik.kg/backend/internal/delivery/ws"
)

type RouterConfig struct {
	TripHandler     *TripHandler
	BookingHandler  *BookingHandler
	DriverHandler   *DriverHandler
	JolCargoHandler *JolCargoHandler
	MatchHandler    *MatchHandler
	WSHub           *ws.Hub
	AllowedOrigins  string
}

func NewRouter(cfg RouterConfig) *gin.Engine {
	gin.SetMode(gin.ReleaseMode)
	r := gin.New()

	r.Use(RecoveryMiddleware())
	r.Use(LoggerMiddleware())
	r.Use(CORSMiddleware(cfg.AllowedOrigins))

	// Health check
	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, dto.SuccessResponse(map[string]string{
			"status":  "healthy",
			"service": "JolCargo (CargoPool KG) Backend API",
			"city":    "Bishkek",
		}))
	})

	// 7. GET /ws/trips/:id — Realtime WebSocket slot matrix stream
	r.GET("/ws/trips/:id", func(c *gin.Context) {
		tripID := c.Param("id")
		ws.ServeTripWS(cfg.WSHub, c.Writer, c.Request, tripID)
	})

	// Fallback WebSocket query endpoint: /ws?trip_id=...
	r.GET("/ws", func(c *gin.Context) {
		tripID := c.Query("trip_id")
		ws.ServeTripWS(cfg.WSHub, c.Writer, c.Request, tripID)
	})

	api := r.Group("/api/v1")
	{
		api.GET("/corridors", cfg.JolCargoHandler.ListCorridors)
		api.GET("/destinations", cfg.TripHandler.ListDestinations)
		api.GET("/pickup-zones", cfg.TripHandler.ListPickupZones)

		api.GET("/trips", cfg.JolCargoHandler.ListTrips) // ?hub=wb_abakanskaya
		api.GET("/trips/:id/slots", cfg.JolCargoHandler.GetTripSlots)
		api.GET("/trips/:id/details", cfg.TripHandler.GetTripDetails)
		api.GET("/trips/:id/route", cfg.MatchHandler.GetTripRoute)

		// JolMatch: груз + адрес + хаб -> лучшие попутные рейсы с готовыми ячейками
		api.POST("/match", cfg.MatchHandler.Match)

		api.POST("/bookings", cfg.JolCargoHandler.CreateBooking)
		api.POST("/slots/book", cfg.BookingHandler.BookSlotsDirect)
		api.GET("/bookings/:id", cfg.BookingHandler.GetBooking)

		driver := api.Group("/driver")
		driver.POST("/checkin-qr", cfg.JolCargoHandler.DriverCheckinQR)
		driver.POST("/complete-trip", cfg.JolCargoHandler.DriverCompleteTrip)
		driver.POST("/scan", cfg.DriverHandler.ScanQR)
		driver.GET("/trips/:id/manifest", cfg.DriverHandler.GetTripManifest)
	}

	return r
}

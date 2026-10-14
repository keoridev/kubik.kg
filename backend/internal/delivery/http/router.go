package http

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"kubik.kg/backend/internal/delivery/http/dto"
	"kubik.kg/backend/internal/delivery/ws"
)

type RouterConfig struct {
	TripHandler      *TripHandler
	BookingHandler   *BookingHandler
	DriverHandler    *DriverHandler
	JolCargoHandler  *JolCargoHandler
	WSHub            *ws.Hub
}

func NewRouter(cfg RouterConfig) *gin.Engine {
	gin.SetMode(gin.ReleaseMode)
	r := gin.New()

	r.Use(RecoveryMiddleware())
	r.Use(LoggerMiddleware())
	r.Use(CORSMiddleware())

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
		// 1. GET /api/v1/corridors — популярные хабы и активные коридоры Бишкека
		if cfg.JolCargoHandler != nil {
			api.GET("/corridors", cfg.JolCargoHandler.ListCorridors)
		}

		// 2. GET /api/v1/trips?hub=wb_abakanskaya — собирающиеся рейсы с прогрессом
		if cfg.JolCargoHandler != nil {
			api.GET("/trips", cfg.JolCargoHandler.ListTrips)
			// 3. GET /api/v1/trips/:id/slots — детальная схема 6 слотов кузова Портера
			api.GET("/trips/:id/slots", cfg.JolCargoHandler.GetTripSlots)
		} else {
			api.GET("/trips", cfg.TripHandler.ListLiveTrips)
			api.GET("/trips/:id", cfg.TripHandler.GetTripDetails)
		}

		// Legacy trip details if requested by ID
		if cfg.TripHandler != nil {
			api.GET("/trips/:id/details", cfg.TripHandler.GetTripDetails)
		}

		// Bishkek Hubs and Pickup Zones
		if cfg.TripHandler != nil {
			api.GET("/destinations", cfg.TripHandler.ListDestinations)
			api.GET("/pickup-zones", cfg.TripHandler.ListPickupZones)
		}

		// 4. POST /api/v1/bookings — бронирование выбранных слотов
		if cfg.JolCargoHandler != nil {
			api.POST("/bookings", cfg.JolCargoHandler.CreateBooking)
		} else {
			api.POST("/bookings", cfg.BookingHandler.CreateBooking)
		}

		// Direct booking route
		if cfg.BookingHandler != nil {
			api.POST("/slots/book", cfg.BookingHandler.BookSlotsDirect)
			api.GET("/bookings/:id", cfg.BookingHandler.GetBooking)
		}

		// Driver Mode endpoints
		driver := api.Group("/driver")
		{
			// 5. POST /api/v1/driver/checkin-qr — приемка мешков по QR/PIN
			if cfg.JolCargoHandler != nil {
				driver.POST("/checkin-qr", cfg.JolCargoHandler.DriverCheckinQR)
			}

			// 6. POST /api/v1/driver/complete-trip — завершение рейса на складе WB / Дордой
			if cfg.JolCargoHandler != nil {
				driver.POST("/complete-trip", cfg.JolCargoHandler.DriverCompleteTrip)
			}

			if cfg.DriverHandler != nil {
				driver.POST("/scan", cfg.DriverHandler.ScanQR)
				driver.GET("/trips/:id/manifest", cfg.DriverHandler.GetTripManifest)
			}
		}
	}

	return r
}

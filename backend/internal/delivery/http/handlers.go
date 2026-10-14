package http

import (
	"errors"
	"fmt"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"kubik.kg/backend/internal/delivery/http/dto"
	"kubik.kg/backend/internal/delivery/ws"
	"kubik.kg/backend/internal/domain"
	"kubik.kg/backend/internal/repository/postgres"
	"kubik.kg/backend/internal/service"
)

type JolCargoHandler struct {
	slotBookingService *service.SlotBookingService
	batchingEngine     *service.BatchingEngineService
	slotBookingRepo    *postgres.SlotBookingRepository
	wsHub              *ws.Hub
}

func NewJolCargoHandler(
	slotBookingService *service.SlotBookingService,
	batchingEngine *service.BatchingEngineService,
	slotBookingRepo *postgres.SlotBookingRepository,
	wsHub *ws.Hub,
) *JolCargoHandler {
	return &JolCargoHandler{
		slotBookingService: slotBookingService,
		batchingEngine:     batchingEngine,
		slotBookingRepo:    slotBookingRepo,
		wsHub:              wsHub,
	}
}

// 1. GET /api/v1/corridors — популярные хабы и активные коридоры Бишкека
func (h *JolCargoHandler) ListCorridors(c *gin.Context) {
	hubs := []map[string]interface{}{
		{
			"id":               "wb_abakanskaya",
			"name":             "СЦ Wildberries (ул. Абаканская, 121)",
			"short_name":       "СЦ Wildberries Абаканская",
			"address":          "ул. Абаканская, 121 (Кудайберген / Фучика)",
			"operating_hours":  "Круглосуточно (24/7)",
			"cutoff_time":      "Приемка рейсов до 17:30",
			"lat":              42.8546,
			"lng":              74.5612,
			"active_corridors": []string{"Восток-5 ➔ ТЭЦ ➔ СЦ WB Абаканская", "Аламедин-1 ➔ ТЭЦ ➔ СЦ WB"},
		},
		{
			"id":               "dordoi",
			"name":             "Рынок Дордой (Северный Склад)",
			"short_name":       "Рынок Дордой",
			"address":          "Объездная трасса / ул. Кожевенная, проход 3",
			"operating_hours":  "06:00 – 16:00",
			"cutoff_time":      "Приемка до 14:00",
			"lat":              42.9463,
			"lng":              74.6295,
			"active_corridors": []string{"Аламедин-1 ➔ ТЭЦ ➔ Рынок Дордой (Север)"},
		},
		{
			"id":               "madina",
			"name":             "ТК Мадина (Склады тканей и фурнитуры)",
			"short_name":       "ТК Мадина",
			"address":          "ул. Шабдан Баатыра, 4/1",
			"operating_hours":  "08:00 – 18:00",
			"cutoff_time":      "Приемка до 16:30",
			"lat":              42.8712,
			"lng":              74.6534,
			"active_corridors": []string{"Ак-Босого ➔ Кудайберген ➔ Рынок Мадина"},
		},
		{
			"id":               "fulfillment_alamedin",
			"name":             "Фулфилмент 'CargoPool Hub' Аламедин",
			"short_name":       "Фулфилмент Аламедин",
			"address":          "ул. Жибек Жолу / ул. Лермонтова",
			"operating_hours":  "08:00 – 20:00",
			"cutoff_time":      "Сортировка до 19:00",
			"lat":              42.8890,
			"lng":              74.6650,
			"active_corridors": []string{"Тунгуч ➔ Восток-5 ➔ Фулфилмент"},
		},
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(map[string]interface{}{
		"city":      "Bishkek",
		"hubs":      hubs,
		"timestamp": time.Now().UTC(),
	}))
}

// 2. GET /api/v1/trips?hub=wb_abakanskaya — собирающиеся рейсы с прогрессом (например, 4/6 слотов)
func (h *JolCargoHandler) ListTrips(c *gin.Context) {
	hubFilter := c.Query("hub")

	trips, err := h.slotBookingRepo.ListLiveTripsProgress(c.Request.Context(), hubFilter)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("FETCH_TRIPS_FAILED", err.Error()))
		return
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(trips))
}

// 3. GET /api/v1/trips/:id/slots — детальная схема кузова Портера (все 6 слотов A1–C2, цены и владельцы)
func (h *JolCargoHandler) GetTripSlots(c *gin.Context) {
	tripIDStr := c.Param("id")
	tripUUID, err := uuid.Parse(tripIDStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_TRIP_ID", "Некорректный UUID рейса"))
		return
	}

	trip, err := h.slotBookingRepo.GetTripByID(c.Request.Context(), tripUUID)
	if err != nil {
		if errors.Is(err, domain.ErrTripNotFound) {
			c.JSON(http.StatusNotFound, dto.ErrorResponse("TRIP_NOT_FOUND", "Сборный рейс не найден"))
			return
		}
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("FETCH_TRIP_FAILED", err.Error()))
		return
	}

	slots, err := h.slotBookingRepo.GetSlotsByTripID(c.Request.Context(), tripUUID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("FETCH_SLOTS_FAILED", err.Error()))
		return
	}

	occupiedCount := 0
	slotResponses := make([]dto.CargoSlotResponse, len(slots))
	for i, s := range slots {
		if s.Status == domain.SlotStatusOccupied {
			occupiedCount++
		}
		slotResponses[i] = dto.FromDomainCargoSlot(s)
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(map[string]interface{}{
		"trip":           dto.FromDomainBatchTrip(*trip),
		"total_slots":    6,
		"occupied_slots": occupiedCount,
		"available_slots": 6 - occupiedCount,
		"progress":       fmt.Sprintf("%d/6", occupiedCount),
		"slots":          slotResponses,
	}))
}

// BookingRequestPayload — входные данные для POST /api/v1/bookings
type BookingRequestPayload struct {
	TripID          string               `json:"trip_id" binding:"required"`
	SlotCodes       []string             `json:"slot_codes" binding:"required,min=1"`
	UnitType        domain.CargoUnitType `json:"unit_type" binding:"required"`
	UnitsCount      int                  `json:"units_count" binding:"required,min=1"`
	WorkshopName    string               `json:"workshop_name" binding:"required"`
	WorkshopID      *string              `json:"workshop_id,omitempty"`
	PickupAddress   string               `json:"pickup_address"`
	PickupCoords    struct {
		Lat float64 `json:"lat"`
		Lng float64 `json:"lng"`
	} `json:"pickup_coords"`
}

// 4. POST /api/v1/bookings — бронирование выбранных слотов (чек в сомах, экономия, qr_code_hash)
func (h *JolCargoHandler) CreateBooking(c *gin.Context) {
	var payload BookingRequestPayload
	if err := c.ShouldBindJSON(&payload); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("VALIDATION_ERROR", err.Error()))
		return
	}

	tripUUID, err := uuid.Parse(payload.TripID)
	if err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_TRIP_ID", "Некорректный UUID рейса"))
		return
	}

	workshopUUID := uuid.New()
	if payload.WorkshopID != nil && *payload.WorkshopID != "" {
		if u, err := uuid.Parse(*payload.WorkshopID); err == nil {
			workshopUUID = u
		}
	}

	pickupAddr := payload.PickupAddress
	if pickupAddr == "" {
		pickupAddr = "г. Бишкек, швейный цех '" + payload.WorkshopName + "'"
	}

	req := service.CreateBookingRequest{
		TripID:            tripUUID,
		WorkshopID:        workshopUUID,
		WorkshopName:      payload.WorkshopName,
		PickupAddress:     pickupAddr,
		PickupLat:         payload.PickupCoords.Lat,
		PickupLng:         payload.PickupCoords.Lng,
		SelectedSlotCodes: payload.SlotCodes,
		UnitType:          payload.UnitType,
		UnitsCount:        payload.UnitsCount,
	}

	order, err := h.slotBookingService.BookSlots(c.Request.Context(), req)
	if err != nil {
		if errors.Is(err, domain.ErrSlotAlreadyTaken) || errors.Is(err, domain.ErrSlotAlreadyBooked) {
			c.JSON(http.StatusConflict, dto.ErrorResponse(
				"SLOT_ALREADY_TAKEN",
				"Один или несколько выбранных слотов уже заняты другим цехом (конфликт конкурентности)",
			))
			return
		}
		if errors.Is(err, domain.ErrInvalidCapacity) {
			c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_CAPACITY", err.Error()))
			return
		}
		if errors.Is(err, domain.ErrSlotsNotFound) {
			c.JSON(http.StatusNotFound, dto.ErrorResponse("SLOTS_NOT_FOUND", err.Error()))
			return
		}
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("BOOKING_FAILED", err.Error()))
		return
	}

	// Отправка в WebSocket обновленной матрицы слотов
	go func() {
		slots, err := h.slotBookingRepo.GetSlotsByTripID(c.Request.Context(), tripUUID)
		if err == nil {
			occ := 0
			for _, s := range slots {
				if s.Status == domain.SlotStatusOccupied {
					occ++
				}
			}
			h.wsHub.BroadcastSlotMatrix(payload.TripID, ws.SlotMatrixPayload{
				Event:         "SLOT_OCCUPIED",
				TripID:        payload.TripID,
				OccupiedCount: occ,
				TotalCount:    6,
				Progress:      fmt.Sprintf("%d/6", occ),
				Slots:         slots,
			})
		}
	}()

	c.JSON(http.StatusCreated, dto.SuccessResponse(map[string]interface{}{
		"booking_id":                  order.ID,
		"trip_id":                     order.TripID,
		"workshop_name":               order.WorkshopName,
		"selected_slot_codes":         order.SelectedSlotCodes,
		"total_price_som":             order.TotalPriceSom,
		"saved_som":                   order.SavedSom,
		"full_porter_comparison_som": 1300,
		"qr_code_hash":                order.QRCodeHash,
		"pin_code":                    order.PinCode,
		"payment_status":              string(order.PaymentStatus),
		"order_status":                order.OrderStatus,
		"escrow_message":              "Средства заморожены в безопасности. Покажите QR водителю при погрузке мешков",
		"created_at":                  order.CreatedAt,
	}))
}

// DriverCheckinRequest — запрос водителя на приемку груза по QR / PIN
type DriverCheckinRequest struct {
	QRCodeHash  string `json:"qr_code_hash"`
	PinCode     string `json:"pin_code"`
	BagPhotoURL string `json:"bag_photo_url"`
}

// 5. POST /api/v1/driver/checkin-qr — приемка мешков водителем Портера
func (h *JolCargoHandler) DriverCheckinQR(c *gin.Context) {
	var req DriverCheckinRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("VALIDATION_ERROR", err.Error()))
		return
	}

	lookupKey := req.QRCodeHash
	if lookupKey == "" {
		lookupKey = req.PinCode
	}
	if lookupKey == "" {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("MISSING_KEY", "Необходимо указать qr_code_hash или pin_code"))
		return
	}

	order, err := h.slotBookingRepo.CheckinQR(c.Request.Context(), lookupKey, req.BagPhotoURL)
	if err != nil {
		if errors.Is(err, domain.ErrBookingNotFound) {
			c.JSON(http.StatusNotFound, dto.ErrorResponse("ORDER_NOT_FOUND", "Заказ с указанным QR-кодом или PIN не найден"))
			return
		}
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("CHECKIN_FAILED", err.Error()))
		return
	}

	// Рассылаем WebSocket push цеху и водителям
	h.wsHub.Broadcast(&ws.EventMessage{
		Type:   ws.EventDriverScanned,
		TripID: order.TripID.String(),
		Payload: map[string]interface{}{
			"event":         "CARGO_LOADED_ON_BOARD",
			"booking_id":    order.ID,
			"workshop_name": order.WorkshopName,
			"slots":         order.SelectedSlotCodes,
			"status":        "loaded_on_board",
			"message":       "Груз на борту, застрахован ✅",
			"bag_photo_url": order.BagPhotoURL,
			"timestamp":     time.Now().UTC(),
		},
	})

	c.JSON(http.StatusOK, dto.SuccessResponse(map[string]interface{}{
		"status":        "success",
		"message":       "Груз на борту, застрахован ✅",
		"booking_id":    order.ID,
		"workshop_name": order.WorkshopName,
		"order_status":  order.OrderStatus,
		"slots":         order.SelectedSlotCodes,
		"bag_photo_url": order.BagPhotoURL,
	}))
}

// CompleteTripRequest — запрос на завершение рейса
type CompleteTripRequest struct {
	TripID   string `json:"trip_id" binding:"required"`
	DriverID string `json:"driver_id"`
}

// 6. POST /api/v1/driver/complete-trip — завершение рейса на складе WB / Дордой и выплата водителю
func (h *JolCargoHandler) DriverCompleteTrip(c *gin.Context) {
	var req CompleteTripRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("VALIDATION_ERROR", err.Error()))
		return
	}

	tripUUID, err := uuid.Parse(req.TripID)
	if err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_TRIP_ID", "Некорректный UUID рейса"))
		return
	}

	totalPool, driverPayout, err := h.slotBookingRepo.CompleteTripAndReleaseEscrow(c.Request.Context(), tripUUID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("COMPLETE_TRIP_FAILED", err.Error()))
		return
	}

	platformComm := totalPool - driverPayout

	// WebSocket уведомление о разгрузке
	h.wsHub.Broadcast(&ws.EventMessage{
		Type:   ws.EventTripStatusChange,
		TripID: req.TripID,
		Payload: map[string]interface{}{
			"event":     "TRIP_COMPLETED",
			"trip_id":   req.TripID,
			"status":    "completed",
			"message":   "Рейс успешно выгружен на складе WB / Дордой",
			"timestamp": time.Now().UTC(),
		},
	})

	c.JSON(http.StatusOK, dto.SuccessResponse(map[string]interface{}{
		"status":                  "success",
		"message":                 "Рейс успешно завершен на складе. Средства Escrow разморожены.",
		"trip_id":                 req.TripID,
		"total_pool_som":          totalPool,
		"driver_payout_som":       driverPayout,
		"platform_commission_som": platformComm,
		"payout_credited_to":      "Внутренний баланс водителя (MBank / ELQR)",
	}))
}

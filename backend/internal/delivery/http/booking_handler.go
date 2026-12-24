package http

import (
	"errors"
	"log/slog"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"kubik.kg/backend/internal/delivery/http/dto"
	"kubik.kg/backend/internal/domain"
	"kubik.kg/backend/internal/service"
)

type BookingHandler struct {
	bookingService     *service.BookingService
	slotBookingService *service.SlotBookingService
}

func NewBookingHandler(
	bookingService *service.BookingService,
	slotBookingService *service.SlotBookingService,
) *BookingHandler {
	return &BookingHandler{
		bookingService:     bookingService,
		slotBookingService: slotBookingService,
	}
}

// respondBookingError переводит доменные ошибки бронирования в HTTP-ответы
func respondBookingError(c *gin.Context, err error) {
	switch {
	case errors.Is(err, domain.ErrSlotAlreadyTaken):
		c.JSON(http.StatusConflict, dto.ErrorResponse("SLOT_ALREADY_TAKEN", "Один или несколько выбранных слотов уже заняты другим цехом"))
	case errors.Is(err, domain.ErrTripAlreadyDeparted):
		c.JSON(http.StatusConflict, dto.ErrorResponse("TRIP_CLOSED", err.Error()))
	case errors.Is(err, domain.ErrTripNotFound):
		c.JSON(http.StatusNotFound, dto.ErrorResponse("TRIP_NOT_FOUND", err.Error()))
	case errors.Is(err, domain.ErrSlotsNotFound):
		c.JSON(http.StatusNotFound, dto.ErrorResponse("SLOTS_NOT_FOUND", err.Error()))
	case errors.Is(err, domain.ErrInvalidCapacity):
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_CAPACITY", err.Error()))
	case errors.Is(err, domain.ErrInvalidCargoUnit):
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_CARGO_UNIT", err.Error()))
	case errors.Is(err, domain.ErrNoSlotsSelected):
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("NO_SLOTS_SELECTED", err.Error()))
	default:
		respondInternal(c, "BOOKING_FAILED", err)
	}
}

// respondInternal пишет причину в лог, а клиенту отдает нейтральный текст без деталей SQL
func respondInternal(c *gin.Context, code string, err error) {
	slog.Error("request failed", "code", code, "path", c.FullPath(), "error", err)
	c.JSON(http.StatusInternalServerError, dto.ErrorResponse(code, "Внутренняя ошибка сервера. Попробуйте позже."))
}

// BookSlotsDirect handles atomic slot booking with FOR UPDATE via SlotBookingService
func (h *BookingHandler) BookSlotsDirect(c *gin.Context) {
	var req service.CreateBookingRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("VALIDATION_ERROR", err.Error()))
		return
	}

	order, err := h.slotBookingService.BookSlots(c.Request.Context(), req)
	if err != nil {
		respondBookingError(c, err)
		return
	}

	c.JSON(http.StatusCreated, dto.SuccessResponse(order))
}

func (h *BookingHandler) GetBooking(c *gin.Context) {
	idStr := c.Param("id")
	bookingID, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_UUID", "Некорректный формат ID бронирования"))
		return
	}

	booking, err := h.bookingService.GetBooking(c.Request.Context(), bookingID)
	if err != nil {
		if errors.Is(err, domain.ErrBookingNotFound) {
			c.JSON(http.StatusNotFound, dto.ErrorResponse("BOOKING_NOT_FOUND", "Бронирование не найдено"))
			return
		}
		respondInternal(c, "FETCH_BOOKING_FAILED", err)
		return
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(dto.FromDomainBooking(*booking)))
}

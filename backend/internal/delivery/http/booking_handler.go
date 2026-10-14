package http

import (
	"errors"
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

// BookSlotsDirect handles atomic slot booking with FOR UPDATE via SlotBookingService
func (h *BookingHandler) BookSlotsDirect(c *gin.Context) {
	var req service.CreateBookingRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("VALIDATION_ERROR", err.Error()))
		return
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
		if errors.Is(err, domain.ErrNoSlotsSelected) {
			c.JSON(http.StatusBadRequest, dto.ErrorResponse("NO_SLOTS_SELECTED", err.Error()))
			return
		}

		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("BOOKING_FAILED", err.Error()))
		return
	}

	c.JSON(http.StatusCreated, dto.SuccessResponse(order))
}

func (h *BookingHandler) CreateBooking(c *gin.Context) {
	var req dto.CreateBookingRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("VALIDATION_ERROR", err.Error()))
		return
	}

	params := service.CreateBookingParams{
		TripID:          req.TripID,
		WorkshopName:    req.WorkshopName,
		ContactPhone:    req.ContactPhone,
		PickupAddress:   req.PickupAddress,
		PickupDistrict:  req.PickupDistrict,
		CargoUnitType:   domain.CargoUnitType(req.CargoUnitType),
		CargoUnitsCount: req.CargoUnitsCount,
		SlotCodes:       req.SlotCodes,
		PaymentMethod:   domain.PaymentMethod(req.PaymentMethod),
	}

	booking, err := h.bookingService.CreateBooking(c.Request.Context(), params)
	if err != nil {
		if errors.Is(err, domain.ErrSlotAlreadyBooked) {
			c.JSON(http.StatusConflict, dto.ErrorResponse(
				"SLOT_ALREADY_BOOKED",
				"Один из выбранных слотов уже забронирован другим цехом. Пожалуйста, обновите кузов.",
			))
			return
		}
		if errors.Is(err, domain.ErrNoSlotsSelected) {
			c.JSON(http.StatusBadRequest, dto.ErrorResponse("NO_SLOTS_SELECTED", err.Error()))
			return
		}
		if errors.Is(err, domain.ErrSlotNotFound) {
			c.JSON(http.StatusNotFound, dto.ErrorResponse("SLOT_NOT_FOUND", err.Error()))
			return
		}
		if errors.Is(err, domain.ErrInvalidCargoUnit) {
			c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_CARGO_UNIT", err.Error()))
			return
		}

		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("BOOKING_FAILED", err.Error()))
		return
	}

	c.JSON(http.StatusCreated, dto.SuccessResponse(dto.FromDomainBooking(*booking)))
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
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("FETCH_BOOKING_FAILED", err.Error()))
		return
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(dto.FromDomainBooking(*booking)))
}

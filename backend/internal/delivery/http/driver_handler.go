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

type DriverHandler struct {
	bookingService *service.BookingService
	tripService    *service.TripService
}

func NewDriverHandler(bookingService *service.BookingService, tripService *service.TripService) *DriverHandler {
	return &DriverHandler{
		bookingService: bookingService,
		tripService:    tripService,
	}
}

func (h *DriverHandler) ScanQR(c *gin.Context) {
	var req dto.ScanQRRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("VALIDATION_ERROR", err.Error()))
		return
	}

	bookingID, err := uuid.Parse(req.BookingID)
	if err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_BOOKING_ID", "Некорректный UUID бронирования"))
		return
	}

	booking, err := h.bookingService.VerifyPinAndMarkLoaded(c.Request.Context(), bookingID, req.Pin, req.PhotoURL)
	if err != nil {
		if errors.Is(err, domain.ErrInvalidPin) {
			c.JSON(http.StatusUnauthorized, dto.ErrorResponse(
				"INVALID_PIN",
				"Неверный 4-значный ПИН. Уточните код у швейного цеха.",
			))
			return
		}
		if errors.Is(err, domain.ErrAlreadyScanned) {
			c.JSON(http.StatusConflict, dto.ErrorResponse("ALREADY_SCANNED", err.Error()))
			return
		}
		if errors.Is(err, domain.ErrBookingNotFound) {
			c.JSON(http.StatusNotFound, dto.ErrorResponse("BOOKING_NOT_FOUND", err.Error()))
			return
		}

		respondInternal(c, "SCAN_FAILED", err)
		return
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(map[string]interface{}{
		"status":            booking.Status,
		"driver_scanned_at": booking.DriverScannedAt,
		"cargo_photo_url":   booking.CargoPhotoURL,
		"message":           "Груз успешно принят на борт Porter. Средства в безопасности.",
	}))
}

func (h *DriverHandler) GetTripManifest(c *gin.Context) {
	tripID := c.Param("id")
	if _, err := uuid.Parse(tripID); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_TRIP_ID", "Некорректный UUID рейса"))
		return
	}

	bookings, err := h.bookingService.ListTripBookings(c.Request.Context(), tripID)
	if err != nil {
		respondInternal(c, "FETCH_MANIFEST_FAILED", err)
		return
	}

	response := make([]dto.BookingResponse, len(bookings))
	for i, b := range bookings {
		response[i] = dto.FromDomainBooking(b)
		// ПИН знает только цех: если показать его водителю, эскроу теряет смысл
		response[i].EscrowPin = ""
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(map[string]interface{}{
		"trip_id":        tripID,
		"total_bookings": len(bookings),
		"manifest":       response,
	}))
}

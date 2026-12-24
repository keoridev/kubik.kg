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

type TripHandler struct {
	tripService *service.TripService
}

func NewTripHandler(tripService *service.TripService) *TripHandler {
	return &TripHandler{tripService: tripService}
}

func (h *TripHandler) GetTripDetails(c *gin.Context) {
	tripID := c.Param("id")
	if _, err := uuid.Parse(tripID); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_TRIP_ID", "Некорректный UUID рейса"))
		return
	}

	details, err := h.tripService.GetTripWithSlots(c.Request.Context(), tripID)
	if err != nil {
		if errors.Is(err, domain.ErrTripNotFound) {
			c.JSON(http.StatusNotFound, dto.ErrorResponse("TRIP_NOT_FOUND", "Сборный рейс не найден"))
			return
		}
		respondInternal(c, "FETCH_TRIP_FAILED", err)
		return
	}

	slotResponses := make([]dto.CargoSlotResponse, len(details.Slots))
	for i, s := range details.Slots {
		slotResponses[i] = dto.FromDomainCargoSlot(s)
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(dto.TripDetailsResponse{
		Trip:  dto.FromDomainBatchTrip(*details.Trip),
		Slots: slotResponses,
	}))
}

func (h *TripHandler) ListDestinations(c *gin.Context) {
	destinations, err := h.tripService.ListDestinations(c.Request.Context())
	if err != nil {
		respondInternal(c, "FETCH_DESTINATIONS_FAILED", err)
		return
	}
	c.JSON(http.StatusOK, dto.SuccessResponse(destinations))
}

func (h *TripHandler) ListPickupZones(c *gin.Context) {
	zones, err := h.tripService.ListPickupZones(c.Request.Context())
	if err != nil {
		respondInternal(c, "FETCH_ZONES_FAILED", err)
		return
	}
	c.JSON(http.StatusOK, dto.SuccessResponse(zones))
}

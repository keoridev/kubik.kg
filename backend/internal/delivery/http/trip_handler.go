package http

import (
	"errors"
	"net/http"

	"github.com/gin-gonic/gin"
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

func (h *TripHandler) ListLiveTrips(c *gin.Context) {
	district := c.Query("district")
	hubID := c.Query("hub_id")

	trips, err := h.tripService.ListLiveTrips(c.Request.Context(), district, hubID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("FETCH_TRIPS_FAILED", err.Error()))
		return
	}

	response := make([]dto.BatchTripResponse, len(trips))
	for i, t := range trips {
		response[i] = dto.FromDomainBatchTrip(t)
	}

	c.JSON(http.StatusOK, dto.SuccessResponse(response))
}

func (h *TripHandler) GetTripDetails(c *gin.Context) {
	tripID := c.Param("id")
	if tripID == "" {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_TRIP_ID", "Не указан ID рейса"))
		return
	}

	details, err := h.tripService.GetTripWithSlots(c.Request.Context(), tripID)
	if err != nil {
		if errors.Is(err, domain.ErrTripNotFound) {
			c.JSON(http.StatusNotFound, dto.ErrorResponse("TRIP_NOT_FOUND", "Сборный рейс не найден"))
			return
		}
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("FETCH_TRIP_FAILED", err.Error()))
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
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("FETCH_DESTINATIONS_FAILED", err.Error()))
		return
	}
	c.JSON(http.StatusOK, dto.SuccessResponse(destinations))
}

func (h *TripHandler) ListPickupZones(c *gin.Context) {
	zones, err := h.tripService.ListPickupZones(c.Request.Context())
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse("FETCH_ZONES_FAILED", err.Error()))
		return
	}
	c.JSON(http.StatusOK, dto.SuccessResponse(zones))
}

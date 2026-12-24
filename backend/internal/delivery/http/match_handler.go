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

type MatchHandler struct {
	matchService *service.MatchService
}

func NewMatchHandler(matchService *service.MatchService) *MatchHandler {
	return &MatchHandler{matchService: matchService}
}

type matchPayload struct {
	Hub          string               `json:"hub" binding:"required"`
	UnitType     domain.CargoUnitType `json:"unit_type" binding:"required"`
	UnitsCount   int                  `json:"units_count" binding:"required,min=1,max=1000"`
	PickupCoords service.GeoPoint     `json:"pickup_coords"`
}

// Match — POST /api/v1/match: лучшие попутные рейсы под груз цеха
func (h *MatchHandler) Match(c *gin.Context) {
	var p matchPayload
	if err := c.ShouldBindJSON(&p); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("VALIDATION_ERROR", err.Error()))
		return
	}
	if err := service.ValidatePickup(p.PickupCoords); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_PICKUP", err.Error()))
		return
	}

	result, err := h.matchService.Match(c.Request.Context(), service.MatchRequest{
		HubID: domain.NormalizeHubID(p.Hub), Pickup: p.PickupCoords, UnitType: p.UnitType, UnitsCount: p.UnitsCount,
	})
	switch {
	case errors.Is(err, domain.ErrUnknownHub):
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("UNKNOWN_HUB", err.Error()))
	case errors.Is(err, domain.ErrInvalidCargoUnit):
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_CARGO_UNIT", err.Error()))
	case errors.Is(err, domain.ErrInvalidCapacity):
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("TOO_MUCH_CARGO", "Груз не помещается в один Porter: разделите его на несколько заявок"))
	case err != nil:
		respondInternal(c, "MATCH_FAILED", err)
	default:
		c.JSON(http.StatusOK, dto.SuccessResponse(result))
	}
}

// GetTripRoute — GET /api/v1/trips/:id/route: точки сбора по порядку с временем прибытия
func (h *MatchHandler) GetTripRoute(c *gin.Context) {
	tripID, err := uuid.Parse(c.Param("id"))
	if err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse("INVALID_TRIP_ID", "Некорректный UUID рейса"))
		return
	}
	route, err := h.matchService.TripRoute(c.Request.Context(), tripID)
	switch {
	case errors.Is(err, domain.ErrTripNotFound):
		c.JSON(http.StatusNotFound, dto.ErrorResponse("TRIP_NOT_FOUND", err.Error()))
	case errors.Is(err, domain.ErrUnknownHub):
		c.JSON(http.StatusUnprocessableEntity, dto.ErrorResponse("UNKNOWN_HUB", err.Error()))
	case err != nil:
		respondInternal(c, "ROUTE_FAILED", err)
	default:
		c.JSON(http.StatusOK, dto.SuccessResponse(route))
	}
}

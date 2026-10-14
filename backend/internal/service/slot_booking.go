package service

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"log/slog"
	"math/big"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"kubik.kg/backend/internal/delivery/ws"
	"kubik.kg/backend/internal/domain"
	"kubik.kg/backend/internal/repository/postgres"
)

// CreateBookingRequest — входные данные для оформления брони слотов
type CreateBookingRequest struct {
	TripID            uuid.UUID            `json:"trip_id" binding:"required"`
	WorkshopID        uuid.UUID            `json:"workshop_id" binding:"required"`
	WorkshopName      string               `json:"workshop_name" binding:"required"`
	PickupAddress     string               `json:"pickup_address" binding:"required"`
	PickupLat         float64              `json:"pickup_lat" binding:"required"`
	PickupLng         float64              `json:"pickup_lng" binding:"required"`
	SelectedSlotCodes []string             `json:"selected_slot_codes" binding:"required,min=1"`
	UnitType          domain.CargoUnitType `json:"unit_type" binding:"required"`
	UnitsCount        int                  `json:"units_count" binding:"required,min=1"`
	BagPhotoURL       *string              `json:"bag_photo_url,omitempty"`
}

type SlotBookingService struct {
	pool  *pgxpool.Pool
	repo  *postgres.SlotBookingRepository
	wsHub *ws.Hub
}

func NewSlotBookingService(
	pool *pgxpool.Pool,
	repo *postgres.SlotBookingRepository,
	wsHub *ws.Hub,
) *SlotBookingService {
	return &SlotBookingService{
		pool:  pool,
		repo:  repo,
		wsHub: wsHub,
	}
}

// CalculatePrice — расчет стоимости с прогрессивной скидкой от объема:
// 1. Первый слот идет по базовой цене (450 или 500 сом).
// 2. Каждый следующий слот получает скидку -50 сом (2-й: -50с, 3-й: -100с), но не ниже 300 сом.
// 3. savedSom = 1300 (цена целого Портера) - totalPrice.
func (s *SlotBookingService) CalculatePrice(slots []domain.CargoSlot) (totalPrice int, savedSom int) {
	const minSlotFloor = 300
	const fullPorterPrice = 1300

	for i, slot := range slots {
		discount := i * 50
		slotPrice := slot.BasePriceSom - discount
		if slotPrice < minSlotFloor {
			slotPrice = minSlotFloor
		}
		totalPrice += slotPrice
	}

	savedSom = fullPorterPrice - totalPrice
	if savedSom < 0 {
		savedSom = 0
	}

	return totalPrice, savedSom
}

// ValidateVolumeCapacity проверяет соответствие объема груза количеству ячеек:
// 1 слот = до 4 мешков ИЛИ до 6 коробок 60х40х40 ИЛИ до 10 рулонов ткани
func (s *SlotBookingService) ValidateVolumeCapacity(
	unitType domain.CargoUnitType,
	unitsCount int,
	slotCount int,
) error {
	if slotCount <= 0 {
		return domain.ErrNoSlotsSelected
	}

	var maxUnitsPerSlot int
	switch unitType {
	case domain.CargoUnitBags:
		maxUnitsPerSlot = 4
	case domain.CargoUnitBoxes:
		maxUnitsPerSlot = 6
	case domain.CargoUnitRolls:
		maxUnitsPerSlot = 10
	default:
		return domain.ErrInvalidCargoUnit
	}

	maxAllowed := slotCount * maxUnitsPerSlot
	if unitsCount > maxAllowed {
		slog.Warn("cargo capacity limit exceeded",
			"unit_type", unitType,
			"units_count", unitsCount,
			"max_allowed", maxAllowed,
			"slots_count", slotCount,
		)
		return domain.ErrInvalidCapacity
	}

	return nil
}

// BookSlots выполняет атомарное бронирование слотов с пессимистической блокировкой FOR UPDATE:
// 1. Открывает транзакцию PostgreSQL (pool.Begin).
// 2. Блокирует слоты (SELECT ... FOR UPDATE).
// 3. Проверяет доступность: если занято -> rollback и ErrSlotAlreadyTaken.
// 4. Проверяет объемный лимит тары (мешки/коробки/рулоны).
// 5. Рассчитывает цену со скидкой через CalculatePrice.
// 6. Переводит слоты в статус 'occupied' с именем цеха.
// 7. Генерирует криптографический 4-значный ПИН и QR-код хеш.
// 8. Сохраняет заказ со статусом 'escrow_held' (MBank/ELQR).
// 9. Коммитит транзакцию и уведомляет WebSocket подписчиков рейса.
func (s *SlotBookingService) BookSlots(
	ctx context.Context,
	req CreateBookingRequest,
) (*domain.BookingOrder, error) {
	if len(req.SelectedSlotCodes) == 0 {
		return nil, domain.ErrNoSlotsSelected
	}

	// 1. Проверяем лимит вместимости до открытия транзакции
	if err := s.ValidateVolumeCapacity(req.UnitType, req.UnitsCount, len(req.SelectedSlotCodes)); err != nil {
		return nil, err
	}

	// 2. Открываем транзакцию PostgreSQL
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to begin booking transaction: %w", err)
	}
	defer func() {
		_ = tx.Rollback(ctx)
	}()

	// 3. Выполняем SELECT ... FOR UPDATE для защиты от состояния гонки
	lockedSlots, err := s.repo.GetSlotsForUpdate(ctx, tx, req.TripID, req.SelectedSlotCodes)
	if err != nil {
		return nil, fmt.Errorf("failed to lock slots for update: %w", err)
	}

	if len(lockedSlots) != len(req.SelectedSlotCodes) {
		return nil, domain.ErrSlotsNotFound
	}

	// 4. Проверяем, что все выбранные слоты находятся в статусе 'available'
	for _, slot := range lockedSlots {
		if slot.Status != domain.SlotStatusAvailable {
			slog.Warn("slot concurrency collision detected",
				"slot_code", slot.SlotCode,
				"current_status", slot.Status,
				"trip_id", req.TripID,
				"attempted_by", req.WorkshopName,
			)
			return nil, domain.ErrSlotAlreadyTaken
		}
	}

	// 5. Расчет динамической стоимости с прогрессивной скидкой
	totalPrice, savedSom := s.CalculatePrice(lockedSlots)

	// 6. Обновляем статус слотов на 'occupied'
	err = s.repo.UpdateSlotsOccupied(
		ctx,
		tx,
		req.TripID,
		req.SelectedSlotCodes,
		req.WorkshopName,
		req.UnitType,
		req.UnitsCount,
	)
	if err != nil {
		return nil, fmt.Errorf("failed to update slot occupancy: %w", err)
	}

	// 7. Генерация 4-значного криптографического PIN-кода (1000..9999)
	pinCode, err := generateSecure4DigitPin()
	if err != nil {
		return nil, fmt.Errorf("failed to generate secure pin: %w", err)
	}

	// 8. Генерация уникального QR-код хеша
	bookingID := uuid.New()
	qrCodeHash := generateQRCodeHash(bookingID, req.TripID, pinCode)

	// 9. Создаем запись заказа с холдированием Escrow
	order := &domain.BookingOrder{
		ID:                bookingID,
		TripID:            req.TripID,
		WorkshopID:        req.WorkshopID,
		WorkshopName:      req.WorkshopName,
		PickupAddress:     req.PickupAddress,
		PickupLat:         req.PickupLat,
		PickupLng:         req.PickupLng,
		SelectedSlotCodes: req.SelectedSlotCodes,
		TotalPriceSom:     totalPrice,
		SavedSom:          savedSom,
		PaymentStatus:     domain.PaymentStatusEscrowHeld,
		QRCodeHash:        qrCodeHash,
		PinCode:           pinCode,
		BagPhotoURL:       req.BagPhotoURL,
		CreatedAt:         time.Now().UTC(),
	}

	if err := s.repo.CreateBookingOrder(ctx, tx, order); err != nil {
		return nil, fmt.Errorf("failed to persist booking order: %w", err)
	}

	// 10. Фиксируем транзакцию
	if err := tx.Commit(ctx); err != nil {
		return nil, fmt.Errorf("failed to commit booking transaction: %w", err)
	}

	slog.Info("booking order placed successfully",
		"booking_id", order.ID,
		"trip_id", order.TripID,
		"workshop", order.WorkshopName,
		"slots", order.SelectedSlotCodes,
		"total_price_som", order.TotalPriceSom,
		"saved_som", order.SavedSom,
		"pin", order.PinCode,
	)

	// 11. Рассылка WebSocket события: все мобильные клиенты увидят занятость
	if s.wsHub != nil {
		s.wsHub.Broadcast(&ws.EventMessage{
			Type:   ws.EventSlotsUpdated,
			TripID: req.TripID.String(),
			Payload: map[string]interface{}{
				"event":                "SLOT_OCCUPIED",
				"trip_id":              req.TripID.String(),
				"occupied_slots":       req.SelectedSlotCodes,
				"occupied_by_workshop": req.WorkshopName,
				"status":               "occupied",
				"timestamp":            time.Now().UTC(),
			},
		})
	}

	return order, nil
}

// generateSecure4DigitPin генерирует криптографически стойкий 4-значный ПИН (1000 - 9999)
func generateSecure4DigitPin() (string, error) {
	n, err := rand.Int(rand.Reader, big.NewInt(9000))
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%04d", n.Int64()+1000), nil
}

// generateQRCodeHash создает уникальный криптографический хеш для QR-талона
func generateQRCodeHash(bookingID uuid.UUID, tripID uuid.UUID, pin string) string {
	raw := fmt.Sprintf("jolkargo:%s:%s:%s:%d", bookingID.String(), tripID.String(), pin, time.Now().UnixNano())
	hash := sha256.Sum256([]byte(raw))
	return hex.EncodeToString(hash[:])
}

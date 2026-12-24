package domain

import "errors"

var (
	ErrSlotAlreadyTaken    = errors.New("один или несколько выбранных слотов уже заняты другим цехом (конфликт конкурентности)")
	ErrSlotAlreadyBooked   = ErrSlotAlreadyTaken
	ErrInvalidCapacity     = errors.New("превышена вместимость слотов: 1 слот = до 4 мешков, до 6 коробок 60х40х40 или до 10 рулонов ткани")
	ErrTripNotFound        = errors.New("сборный рейс не найден")
	ErrSlotsNotFound       = errors.New("указанные слоты не найдены в данном рейсе")
	ErrSlotNotFound        = ErrSlotsNotFound
	ErrNoSlotsSelected     = errors.New("не выбрано ни одного слота в кузове")
	ErrBookingNotFound     = errors.New("бронирование не найдено")
	ErrInvalidPin          = errors.New("неверный 4-значный ПИН сдачи груза")
	ErrAlreadyScanned      = errors.New("груз уже отсканирован и принят водителем")
	ErrInvalidCargoUnit    = errors.New("недопустимый тип тары (разрешено: bags, boxes, rolls)")
	ErrAmbiguousPin        = errors.New("этот ПИН совпал у нескольких заказов: отсканируйте QR-код")
	ErrTripAlreadyClosed   = errors.New("рейс уже завершен, выплата проведена")
	ErrNothingLoaded       = errors.New("ни один груз не принят на борт: завершать рейс рано")
	ErrUnknownHub          = errors.New("неизвестный хаб назначения")
	ErrTripAlreadyDeparted = errors.New("рейс уже выехал, бронирование закрыто")
)

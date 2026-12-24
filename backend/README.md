# JolCargo: бэкенд

Бэкенд на **Go 1.23+** для B2B-платформы сборных городских грузоперевозок **JolCargo (CargoPool KG)** в г. Бишкек.

Платформа решает ключевую логистическую проблему швейных цехов и селлеров маркетплейсов (Wildberries, Ozon, Дордой, Мадина): вместо аренды целого Hyundai Porter за 1 300 сом малый бизнес бронирует **отдельные стандартизированные ячейки (слоты A1, A2, B1, B2, C1, C2)** в кузове по цене 400–450 сом с защитой сделки (Escrow).

---

## Структура

```
backend/
├── cmd/api/main.go            # Сборка зависимостей, graceful shutdown
├── config/                    # Переменные окружения
├── internal/
│   ├── domain/                # Сущности и доменные ошибки
│   ├── repository/postgres/   # pgx, транзакции, SELECT ... FOR UPDATE
│   ├── service/
│   │   ├── match_service.go   # JolMatch: крюк, порядок погрузки, рейтинг
│   │   ├── slot_booking.go    # Бронь, цена, приёмка, выплата
│   │   └── batching_engine.go # Расстояния: гаверсинус или 2GIS
│   └── delivery/
│       ├── http/              # Gin, DTO, middleware
│       └── ws/                # Комнаты по trip_id
└── migrations/
    ├── 001_init.up.sql
    └── 002_directory_and_match.up.sql  # Можно применять повторно
```

## Ключевые решения

**Двойная бронь невозможна.** Строки мест блокируются через `SELECT ... FOR UPDATE` всегда в одном порядке. Проигравший получает `409 SLOT_ALREADY_TAKEN`.

**Цена.** Места сортируются по коду, i-е по счёту (с нуля) дешевле на `50·i` сом, минимум 300. Целый Porter — 1300 сом.

**Рейтинг JolMatch.** Из 100 вычитается 8 за километр крюка, 4 за час ожидания, 1 за каждые 25 сом сверх самого дешёвого варианта и 15, если груз ломает порядок погрузки.

**ПИН и QR** видит только цех в ответе на бронь. В манифест водителя и логи ПИН не попадает.

## Запуск

```bash
docker compose up --build -d
```

```bash
curl http://localhost:8080/health
```

Настройки перечислены в `.env.example`. База снаружи доступна на порту 5433.

---

## Спецификация REST API

### 1. Популярные хабы и активные коридоры Бишкека
`GET /api/v1/corridors`
Возвращает список логистических хабов (СЦ Wildberries ул. Абаканская 121, Рынок Дордой, ТК Мадина, Фулфилмент Аламедин) с координатами WGS-84, временем приемки и активными коридорами.

### 2. Собирающиеся сборные рейсы
`GET /api/v1/trips?hub=wb_abakanskaya`
Возвращает список собирающихся рейсов с прогрессом заполнения кузова (например, `4/6` слотов):
```json
{
  "success": true,
  "data": [
    {
      "id": "a0000000-0000-0000-0000-000000000001",
      "corridor_name": "Восток-5 ➔ ТЭЦ ➔ СЦ WB Абаканская",
      "destination_hub": "СЦ Wildberries, ул. Абаканская, 121",
      "departure_time": "14:30",
      "driver_name": "Азамат К.",
      "truck_plate": "01KG 774 AB",
      "occupied_slots": 2,
      "total_slots": 6,
      "progress": "2/6",
      "status": "collecting",
      "full_truck_price_som": 1300
    }
  ]
}
```

### 3. Детальная схема кузова Портера (6 слотов A1–C2)
`GET /api/v1/trips/:id/slots`
Возвращает интерактивную матрицу ячеек:
```json
{
  "success": true,
  "data": {
    "total_slots": 6,
    "occupied_slots": 2,
    "available_slots": 4,
    "progress": "2/6",
    "slots": [
      {
        "id": "b0000000-0000-0000-0001-000000000001",
        "trip_id": "a0000000-0000-0000-0000-000000000001",
        "slot_code": "A1",
        "position_label": "У кабины",
        "base_price_som": 450,
        "status": "occupied",
        "occupied_by_workshop": "Швейный цех \"Айпери\"",
        "unit_type": "bags",
        "units_count": 4,
        "is_lifo": false
      },
      {
        "id": "b0000000-0000-0000-0001-000000000003",
        "trip_id": "a0000000-0000-0000-0000-000000000001",
        "slot_code": "B1",
        "position_label": "Центр кузова",
        "base_price_som": 450,
        "status": "available",
        "is_lifo": false
      },
      {
        "id": "b0000000-0000-0000-0001-000000000005",
        "trip_id": "a0000000-0000-0000-0000-000000000001",
        "slot_code": "C1",
        "position_label": "У задних дверей - LIFO",
        "base_price_som": 500,
        "status": "available",
        "is_lifo": true
      }
    ]
  }
}
```

### 4. Бронирование ячеек кузова швейным цехом (Escrow Защита)
`POST /api/v1/bookings`
Тело запроса:
```json
{
  "trip_id": "a0000000-0000-0000-0000-000000000001",
  "slot_codes": ["B1", "B2"],
  "unit_type": "bags",
  "units_count": 8,
  "workshop_name": "Швейный цех 'Бермет'",
  "pickup_address": "ул. Лермонтова, 1А (район ТЭЦ)",
  "pickup_coords": {
    "lat": 42.8765,
    "lng": 74.6345
  }
}
```

Успешный ответ (`201 Created`):
```json
{
  "success": true,
  "data": {
    "booking_id": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "trip_id": "a0000000-0000-0000-0000-000000000001",
    "workshop_name": "Швейный цех 'Бермет'",
    "selected_slot_codes": ["B1", "B2"],
    "total_price_som": 850,
    "saved_som": 450,
    "full_porter_comparison_som": 1300,
    "qr_code_hash": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
    "pin_code": "4829",
    "payment_status": "escrow_held",
    "order_status": "booked",
    "escrow_message": "Средства заморожены в безопасности. Покажите QR водителю при погрузке мешков"
  }
}
```

Конфликт при одновременной попытке занять слот (`409 Conflict`):
```json
{
  "success": false,
  "error": {
    "code": "SLOT_ALREADY_TAKEN",
    "message": "Один или несколько выбранных слотов уже заняты другим цехом"
  }
}
```

### 5. Приемка мешков водителем Портера (Check-in по QR/PIN)
`POST /api/v1/driver/checkin-qr`
Тело запроса:
```json
{
  "qr_code_hash": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  "pin_code": "4829",
  "bag_photo_url": "https://storage.jolkargo.kg/proofs/trip-1-b1-proof.jpg"
}
```

Ответ:
```json
{
  "success": true,
  "data": {
    "status": "success",
    "message": "Груз на борту ✅",
    "order_status": "loaded_on_board",
    "slots": ["B1", "B2"]
  }
}
```
*Сервер автоматически пушит событие в WebSocket цеха: "Груз на борту".*

### 6. Завершение рейса на складе WB / Дордой (Выплата водителю)
`POST /api/v1/driver/complete-trip`
Тело запроса:
```json
{
  "trip_id": "a0000000-0000-0000-0000-000000000001",
  "driver_id": "driver-azamat"
}
```

Ответ:
```json
{
  "success": true,
  "data": {
    "status": "success",
    "message": "Рейс успешно завершен на складе. Средства Escrow разморожены.",
    "trip_id": "a0000000-0000-0000-0000-000000000001",
    "total_pool_som": 1800,
    "driver_payout_som": 1530,
    "platform_commission_som": 270,
    "payout_credited_to": "Внутренний баланс водителя (MBank / ELQR)"
  }
}
```

### 7. Подбор рейса (JolMatch)
`POST /api/v1/match`
```json
{
  "hub": "wb",
  "unit_type": "bags",
  "units_count": 6,
  "pickup_coords": { "lat": 42.8765, "lng": 74.6345 }
}
```
Ответ, лучшее предложение первым:
```json
{
  "success": true,
  "data": {
    "slots_needed": 2,
    "offers": [
      {
        "trip_id": "a0000000-0000-0000-0000-000000000004",
        "driver_name": "Эрмек Т.",
        "slot_codes": ["A1", "A2"],
        "total_price_som": 850,
        "saved_som": 450,
        "whole_truck_cheaper": false,
        "detour_km": 2.5,
        "stop_number": 1,
        "pickup_at": "2026-12-24T11:26:42Z",
        "load_order_ok": true,
        "driver_extra_som": 723,
        "score": 77
      }
    ]
  }
}
```

### Остальные маршруты
- `GET /api/v1/destinations`, `GET /api/v1/pickup-zones` — справочники
- `GET /api/v1/trips/:id/details`, `GET /api/v1/trips/:id/route` — рейс и остановки
- `GET /api/v1/bookings/:id`, `POST /api/v1/slots/book`
- `POST /api/v1/driver/scan`, `GET /api/v1/driver/trips/:id/manifest`

---

## Realtime WebSocket API

Подключение клиента (Flutter Mobile/Web, React на `localhost:5173`):
```
ws://localhost:8080/ws/trips/:id
```
Сервер в реальном времени пушит JSON с обновленной матрицей ячеек `A1–C2` при каждом бронировании или сканировании водителем:
```json
{
  "type": "SLOTS_UPDATED",
  "payload": {
    "event": "SLOT_OCCUPIED",
    "trip_id": "a0000000-0000-0000-0000-000000000001",
    "occupied_count": 4,
    "total_count": 6,
    "progress": "4/6",
    "slots": [ ... ]
  }
}
```
Клиенты могут также использовать `GET /ws?trip_id=...` с ping/pong heartbeat (30 сек).

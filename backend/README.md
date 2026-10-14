# JolCargo (CargoPool KG) — High-Concurrency Go Backend

Высоконагруженный бэкенд на **Go 1.23+** для B2B-платформы сборных городских грузоперевозок **JolCargo (CargoPool KG)** в г. Бишкек.

Платформа решает ключевую логистическую проблему швейных цехов и селлеров маркетплейсов (Wildberries, Ozon, Дордой, Мадина): вместо аренды целого Hyundai Porter за 1 300 сом малый бизнес бронирует **отдельные стандартизированные ячейки (слоты A1, A2, B1, B2, C1, C2)** в кузове по цене 400–450 сом с защитой сделки (Escrow).

---

## Архитектура: Clean Architecture

Проект спроектирован по принципам чистой архитектуры с четким разделением слоев и инверсией зависимостей:

```
backend/
├── cmd/
│   └── api/
│       └── main.go                 # Точка входа: DI, graceful shutdown, slog
├── config/
│   └── config.go                   # Конфигурация из переменных окружения
├── internal/
│   ├── domain/                     # Бизнес-сущности и ошибки (чистый Go, 0 зависимостей)
│   │   ├── batch_trip.go           # Рейс, модель Porter, коридоры
│   │   ├── cargo_slot.go           # Слоты кузова (A1, A2, B1, B2, C1, C2, LIFO)
│   │   ├── booking.go              # Бронь, Escrow ПИН-код, упаковка (мешки/коробки/рулоны)
│   │   ├── hub.go                  # Хабы (WB Абаканская, 121) и зоны (ТЭЦ, Восток-5)
│   │   └── errors.go               # Доменные ошибки (ErrSlotAlreadyBooked и др.)
│   ├── repository/                 # Слой работы с БД
│   │   ├── interfaces.go           # Контракты репозиториев и Transactor
│   │   └── postgres/
│   │       ├── pool.go             # pgxpool.Pool с настройками пула
│   │       ├── slot_repo.go        # SELECT ... FOR UPDATE пессимистические блокировки
│   │       ├── trip_repo.go        # Рейсы и обновление счетчиков
│   │       ├── booking_repo.go     # Бронирования и валидация Escrow PIN
│   │       └── hub_repo.go         # PostGIS точки (ST_X, ST_Y) и полигоны
│   ├── service/                    # Бизнес-логика приложения
│   │   ├── pricing_service.go      # Динамический расчет скидок от объема (LIFO)
│   │   ├── trip_service.go         # Выдача рейсов и состояния кузова
│   │   └── booking_service.go      # Атомарные транзакции бронирования + WS broadcast
│   └── delivery/                   # Слой взаимодействия с внешним миром
│       ├── http/                   # Gin REST API
│       │   ├── dto/                # Request / Response структуры с тегами валидации
│       │   ├── middleware.go       # CORS, structured JSON slog, recovery
│       │   ├── router.go           # Маршрутизация API v1
│       │   ├── trip_handler.go     # Эндпоинты рейсов и хабов
│       │   ├── booking_handler.go  # Эндпоинт бронирования с обработкой 409 Conflict
│       │   └── driver_handler.go   # Эндпоинт сканирования QR и манифеста рейса
│       └── ws/                     # Realtime WebSockets
│           ├── hub.go              # Hub с изоляцией по комнатам trip_id
│           ├── client.go           # Чтение/запись, ping-pong heartbeat
│           └── message.go          # Протокол WebSocket событий
├── migrations/
│   ├── 000001_init_schema.up.sql   # Таблицы + PostGIS геометрия
│   └── 000002_seed_data.up.sql     # Бишкекские коридоры, хабы и Портеры
├── Dockerfile                      # Multi-stage сборка (Go 1.23 -> Alpine 3.20)
├── docker-compose.yml              # PostGIS 16 + Go API
└── .env.example
```

---

## Ключевые архитектурные решения

### 1. Предотвращение Double-Booking (Конкурентная безопасность)
При одновременной попытке нескольких швейных цехов забронировать один и тот же слот (например, `B1`), сервис `BookingService` выполняет транзакцию на уровне PostgreSQL через `jackc/pgx/v5`:
```sql
SELECT id, trip_id, slot_code, position_row, position_col, status, price_som, booking_id
FROM cargo_slots
WHERE trip_id = $1 AND slot_code = ANY($2)
FOR UPDATE;
```
Если хотя бы один из запрошенных слотов уже имеет статус `reserved` или `occupied`, транзакция немедленно откатывается (`Rollback`), и клиенту возвращается:
- **HTTP Status:** `409 Conflict`
- **Error Code:** `SLOT_ALREADY_BOOKED`

### 2. Динамический расчет скидки от объема (LIFO Volume Discount)
- 1-й слот: базовая ставка (например, 450 сом)
- 2-й слот: скидка 50 сом (итого 850 сом)
- 3-й слот: скидка 100 сом (итого 1 250 сом)
- Экономия цеха относительно индивидуального найма Портера (1 300 сом) наглядно рассчитывается и возвращается в DTO.

### 3. Realtime WebSockets
При успешном бронировании любого слота в кузове сервер рассылает событие всем подключенным клиентам, просматривающим данный рейс:
```json
{
  "type": "SLOT_RESERVED",
  "trip_id": "trip-bishkek-wb-001",
  "payload": {
    "slot_codes": ["B1"],
    "occupied_slots": 3,
    "total_slots": 6,
    "timestamp": "2026-10-14T14:30:00Z"
  }
}
```

### 4. Цифровой талон погрузки (Escrow Защита)
При бронировании генерируется криптографически безопасный 4-значный ПИН-код (`pickup_pin`, например `4829`). Деньги замораживаются до тех пор, пока водитель Портера не отсканирует QR-код цеха в точке сбора и сервер не подтвердит совпадение ПИНа через `POST /api/v1/driver/scan`.

---

## Быстрый запуск через Docker Compose

### 1. Запуск базы данных с PostGIS и API сервера:
```bash
docker compose up --build -d
```

### 2. Проверка статуса контейнеров:
```bash
docker compose ps
```
Контейнер базы `jolkargo_postgres` автоматически применит миграции и сиды из папки `/docker-entrypoint-initdb.d/`.

### 3. Проверка работоспособности:
```bash
curl http://localhost:8080/health
```
Ответ:
```json
{
  "status": "ok",
  "service": "jolkargo-api",
  "city": "Bishkek",
  "time": "2026-10-14T12:00:00Z"
}
```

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
  "status": "success",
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
  "status": "success",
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
  "status": "success",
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
  "status": "error",
  "error": {
    "code": "SLOT_ALREADY_TAKEN",
    "message": "Один или несколько выбранных слотов уже заняты другим цехом (конфликт конкурентности)"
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
  "status": "success",
  "data": {
    "status": "success",
    "message": "Груз на борту, застрахован ✅",
    "order_status": "loaded_on_board",
    "slots": ["B1", "B2"]
  }
}
```
*Сервер автоматически пушит событие в WebSocket цеха: "Груз на борту, застрахован".*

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
  "status": "success",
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

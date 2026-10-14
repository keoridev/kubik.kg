-- 001_init.up.sql: JolCargo (CargoPool KG) Schema & Bishkek Seed Data
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;

-- 1. Таблица сборных рейсов Hyundai Porter
CREATE TABLE IF NOT EXISTS batch_trips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    corridor_name VARCHAR(255) NOT NULL,
    destination_hub VARCHAR(255) NOT NULL,
    departure_time TIMESTAMP WITH TIME ZONE NOT NULL,
    driver_name VARCHAR(128) NOT NULL,
    truck_plate VARCHAR(32) NOT NULL,
    full_truck_price_som INT NOT NULL DEFAULT 1300,
    status VARCHAR(32) NOT NULL DEFAULT 'collecting', -- 'collecting', 'in_transit', 'completed'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Таблица слотов (ячеек) кузова Портера
CREATE TABLE IF NOT EXISTS cargo_slots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES batch_trips(id) ON DELETE CASCADE,
    slot_code VARCHAR(8) NOT NULL, -- 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'
    position_label VARCHAR(128) NOT NULL, -- 'У кабины', 'Центр кузова', 'У задних дверей - LIFO'
    base_price_som INT NOT NULL DEFAULT 450, -- 450 для A/B, 500 для C
    status VARCHAR(32) NOT NULL DEFAULT 'available', -- 'available', 'reserved', 'occupied'
    occupied_by_workshop VARCHAR(255),
    unit_type VARCHAR(32), -- 'bags', 'boxes', 'rolls'
    units_count INT,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT uq_trip_slot UNIQUE (trip_id, slot_code)
);

-- 3. Таблица заказов бронирования (Escrow)
CREATE TABLE IF NOT EXISTS booking_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES batch_trips(id),
    workshop_id UUID NOT NULL,
    workshop_name VARCHAR(255) NOT NULL,
    pickup_address VARCHAR(255) NOT NULL,
    pickup_lat NUMERIC(10, 7) NOT NULL,
    pickup_lng NUMERIC(10, 7) NOT NULL,
    pickup_location GEOMETRY(Point, 4326),
    selected_slot_codes TEXT[] NOT NULL,
    total_price_som INT NOT NULL,
    saved_som INT NOT NULL,
    payment_status VARCHAR(32) NOT NULL DEFAULT 'escrow_held', -- 'pending_elqr', 'escrow_held', 'released_to_driver'
    qr_code_hash VARCHAR(255) NOT NULL UNIQUE,
    pin_code VARCHAR(4) NOT NULL,
    bag_photo_url VARCHAR(512),
    order_status VARCHAR(32) NOT NULL DEFAULT 'booked', -- 'booked', 'loaded_on_board', 'delivered'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Индексы для сверхбыстрого поиска и блокировки FOR UPDATE
CREATE INDEX IF NOT EXISTS idx_cargo_slots_trip_code ON cargo_slots (trip_id, slot_code);
CREATE INDEX IF NOT EXISTS idx_cargo_slots_status ON cargo_slots (trip_id, status);
CREATE INDEX IF NOT EXISTS idx_batch_trips_status ON batch_trips (status);
CREATE INDEX IF NOT EXISTS idx_booking_orders_trip_id ON booking_orders (trip_id);
CREATE INDEX IF NOT EXISTS idx_booking_orders_qr_hash ON booking_orders (qr_code_hash);
CREATE INDEX IF NOT EXISTS idx_booking_orders_pickup_loc ON booking_orders USING GIST (pickup_location);

-- =========================================================================
-- СИДИРОВАНИЕ: 3 реальных сборных рейса по г. Бишкек с 6 слотами в каждом
-- =========================================================================

-- Рейс 1: Восток-5 -> ТЭЦ -> СЦ WB Абаканская (СЦ Wildberries)
INSERT INTO batch_trips (id, corridor_name, destination_hub, departure_time, driver_name, truck_plate, full_truck_price_som, status)
VALUES (
    'a0000000-0000-0000-0000-000000000001',
    'Восток-5 ➔ ТЭЦ ➔ СЦ WB Абаканская',
    'СЦ Wildberries, ул. Абаканская, 121',
    NOW() + INTERVAL '1 hour 45 minutes',
    'Азамат К.',
    '01KG 774 AB',
    1300,
    'collecting'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO cargo_slots (id, trip_id, slot_code, position_label, base_price_som, status, occupied_by_workshop, unit_type, units_count) VALUES
('b0000000-0000-0000-0001-000000000001', 'a0000000-0000-0000-0000-000000000001', 'A1', 'У кабины', 450, 'occupied', 'Швейный цех "Айпери"', 'bags', 4),
('b0000000-0000-0000-0001-000000000002', 'a0000000-0000-0000-0000-000000000001', 'A2', 'У кабины', 450, 'occupied', 'Швейный цех "Айпери"', 'bags', 3),
('b0000000-0000-0000-0001-000000000003', 'a0000000-0000-0000-0000-000000000001', 'B1', 'Центр кузова', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0001-000000000004', 'a0000000-0000-0000-0000-000000000001', 'B2', 'Центр кузова', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0001-000000000005', 'a0000000-0000-0000-0000-000000000001', 'C1', 'У задних дверей - LIFO', 500, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0001-000000000006', 'a0000000-0000-0000-0000-000000000001', 'C2', 'У задних дверей - LIFO', 500, 'available', NULL, NULL, NULL)
ON CONFLICT (id) DO NOTHING;

-- Рейс 2: Аламедин-1 -> ТЭЦ -> Рынок Дордой (Север)
INSERT INTO batch_trips (id, corridor_name, destination_hub, departure_time, driver_name, truck_plate, full_truck_price_som, status)
VALUES (
    'a0000000-0000-0000-0000-000000000002',
    'Аламедин-1 ➔ ТЭЦ ➔ Рынок Дордой (Север)',
    'Рынок Дордой, Проход 3, Склады',
    NOW() + INTERVAL '3 hours 15 minutes',
    'Бакыт Т.',
    '01KG 512 AC',
    1300,
    'collecting'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO cargo_slots (id, trip_id, slot_code, position_label, base_price_som, status, occupied_by_workshop, unit_type, units_count) VALUES
('b0000000-0000-0000-0002-000000000001', 'a0000000-0000-0000-0000-000000000002', 'A1', 'У кабины', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0002-000000000002', 'a0000000-0000-0000-0000-000000000002', 'A2', 'У кабины', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0002-000000000003', 'a0000000-0000-0000-0000-000000000002', 'B1', 'Центр кузова', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0002-000000000004', 'a0000000-0000-0000-0000-000000000002', 'B2', 'Центр кузова', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0002-000000000005', 'a0000000-0000-0000-0000-000000000002', 'C1', 'У задних дверей - LIFO', 500, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0002-000000000006', 'a0000000-0000-0000-0000-000000000002', 'C2', 'У задних дверей - LIFO', 500, 'available', NULL, NULL, NULL)
ON CONFLICT (id) DO NOTHING;

-- Рейс 3: Ак-Босого -> Кудайберген -> Рынок Мадина
INSERT INTO batch_trips (id, corridor_name, destination_hub, departure_time, driver_name, truck_plate, full_truck_price_som, status)
VALUES (
    'a0000000-0000-0000-0000-000000000003',
    'Ак-Босого ➔ Кудайберген ➔ Рынок Мадина',
    'ТК Мадина, ул. Шабдан Баатыра 4/1',
    NOW() + INTERVAL '5 hours',
    'Нурлан С.',
    '01KG 889 BF',
    1300,
    'collecting'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO cargo_slots (id, trip_id, slot_code, position_label, base_price_som, status, occupied_by_workshop, unit_type, units_count) VALUES
('b0000000-0000-0000-0003-000000000001', 'a0000000-0000-0000-0000-000000000003', 'A1', 'У кабины', 450, 'occupied', 'Цех "Bishkek Fashion"', 'rolls', 8),
('b0000000-0000-0000-0003-000000000002', 'a0000000-0000-0000-0000-000000000003', 'A2', 'У кабины', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0003-000000000003', 'a0000000-0000-0000-0000-000000000003', 'B1', 'Центр кузова', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0003-000000000004', 'a0000000-0000-0000-0000-000000000003', 'B2', 'Центр кузова', 450, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0003-000000000005', 'a0000000-0000-0000-0000-000000000003', 'C1', 'У задних дверей - LIFO', 500, 'available', NULL, NULL, NULL),
('b0000000-0000-0000-0003-000000000006', 'a0000000-0000-0000-0000-000000000003', 'C2', 'У задних дверей - LIFO', 500, 'available', NULL, NULL, NULL)
ON CONFLICT (id) DO NOTHING;

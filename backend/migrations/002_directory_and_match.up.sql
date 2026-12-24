-- 002: справочники хабов/зон, координаты рейсов для JolMatch, данные заказа для манифеста.
-- Идемпотентна: можно накатывать поверх существующей базы с 001_init.

CREATE TABLE IF NOT EXISTS destinations (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    short_name VARCHAR(128) NOT NULL,
    address VARCHAR(255) NOT NULL,
    hub_type VARCHAR(64) NOT NULL,
    location GEOMETRY(Point, 4326) NOT NULL,
    operating_hours VARCHAR(128) NOT NULL,
    cutoff_time VARCHAR(128) NOT NULL
);

CREATE TABLE IF NOT EXISTS pickup_zones (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(128) NOT NULL,
    district VARCHAR(128) NOT NULL,
    estimated_minutes INT NOT NULL DEFAULT 15,
    active_workshops INT NOT NULL DEFAULT 0,
    lat DOUBLE PRECISION NOT NULL,
    lng DOUBLE PRECISION NOT NULL
);

INSERT INTO destinations (id, name, short_name, address, hub_type, location, operating_hours, cutoff_time) VALUES
('wb_abakanskaya', 'СЦ Wildberries (ул. Абаканская, 121)', 'СЦ WB Абаканская', 'ул. Абаканская, 121', 'marketplace', ST_SetSRID(ST_MakePoint(74.5612, 42.8546), 4326), 'Круглосуточно (24/7)', 'Приемка рейсов до 17:30'),
('dordoi', 'Рынок Дордой (Северный Склад)', 'Рынок Дордой', 'Объездная трасса / ул. Кожевенная, проход 3', 'market', ST_SetSRID(ST_MakePoint(74.6295, 42.9463), 4326), '06:00 – 16:00', 'Приемка до 14:00'),
('madina', 'ТК Мадина (Ткани и фурнитура)', 'ТК Мадина', 'ул. Шабдан Баатыра, 4/1', 'market', ST_SetSRID(ST_MakePoint(74.6534, 42.8712), 4326), '08:00 – 18:00', 'Приемка до 16:30'),
('fulfillment_alamedin', 'Фулфилмент CargoPool Hub Аламедин', 'Фулфилмент Аламедин', 'ул. Жибек Жолу / ул. Лермонтова', 'cargo_hub', ST_SetSRID(ST_MakePoint(74.6650, 42.8890), 4326), '08:00 – 20:00', 'Сортировка до 19:00')
ON CONFLICT (id) DO NOTHING;

-- Координаты зон — приблизительные центры районов
INSERT INTO pickup_zones (id, name, district, estimated_minutes, active_workshops, lat, lng) VALUES
('vostok_5', 'Восток-5', 'Свердловский район', 15, 42, 42.8712, 74.6394),
('tec_area', 'Район ТЭЦ', 'Свердловский район', 20, 68, 42.8765, 74.6345),
('tunguch', 'мкр. Тунгуч', 'Октябрьский район', 25, 35, 42.8450, 74.6780),
('alamedin_1', 'Аламедин-1', 'Свердловский район', 20, 51, 42.8795, 74.6650),
('ak_bosogo', 'Ак-Босого', 'Ленинский район', 30, 29, 42.8650, 74.5200),
('kyzyl_asker', 'Кызыл-Аскер', 'Первомайский район', 25, 38, 42.8850, 74.5400)
ON CONFLICT (id) DO NOTHING;

ALTER TABLE batch_trips
    ADD COLUMN IF NOT EXISTS hub_id VARCHAR(64) REFERENCES destinations(id),
    ADD COLUMN IF NOT EXISTS origin_lat DOUBLE PRECISION,
    ADD COLUMN IF NOT EXISTS origin_lng DOUBLE PRECISION;

UPDATE batch_trips SET hub_id = 'wb_abakanskaya', origin_lat = 42.8712, origin_lng = 74.6394
WHERE id = 'a0000000-0000-0000-0000-000000000001' AND hub_id IS NULL;
UPDATE batch_trips SET hub_id = 'dordoi', origin_lat = 42.8795, origin_lng = 74.6650
WHERE id = 'a0000000-0000-0000-0000-000000000002' AND hub_id IS NULL;
UPDATE batch_trips SET hub_id = 'madina', origin_lat = 42.8650, origin_lng = 74.5200
WHERE id = 'a0000000-0000-0000-0000-000000000003' AND hub_id IS NULL;

ALTER TABLE booking_orders
    ADD COLUMN IF NOT EXISTS contact_phone VARCHAR(32) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS unit_type VARCHAR(32) NOT NULL DEFAULT 'bags',
    ADD COLUMN IF NOT EXISTS units_count INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS loaded_at TIMESTAMP WITH TIME ZONE;

CREATE INDEX IF NOT EXISTS idx_booking_orders_active_pin ON booking_orders (pin_code) WHERE order_status = 'booked';
CREATE INDEX IF NOT EXISTS idx_batch_trips_hub_status ON batch_trips (hub_id, status);

-- Второй рейс на WB: демо-подбору нужно из чего выбирать
INSERT INTO batch_trips (id, corridor_name, destination_hub, hub_id, origin_lat, origin_lng, departure_time, driver_name, truck_plate)
VALUES ('a0000000-0000-0000-0000-000000000004', 'Тунгуч ➔ Аламедин-1 ➔ СЦ WB Абаканская', 'СЦ Wildberries, ул. Абаканская, 121',
        'wb_abakanskaya', 42.8450, 74.6780, NOW() + INTERVAL '2 hours 30 minutes', 'Эрмек Т.', '08KG 345 BB')
ON CONFLICT (id) DO NOTHING;

INSERT INTO cargo_slots (trip_id, slot_code, position_label, base_price_som)
SELECT 'a0000000-0000-0000-0000-000000000004', v.code, v.label, v.price
FROM (VALUES ('A1','У кабины',450), ('A2','У кабины',450), ('B1','Центр кузова',450),
             ('B2','Центр кузова',450), ('C1','У задних дверей - LIFO',500), ('C2','У задних дверей - LIFO',500)) AS v(code, label, price)
ON CONFLICT (trip_id, slot_code) DO NOTHING;

-- Ячейки из 001 были заняты без заказов: ни манифеста, ни эскроу. Добавляем сами заказы.
INSERT INTO booking_orders (id, trip_id, workshop_id, workshop_name, contact_phone, pickup_address, pickup_lat, pickup_lng, pickup_location,
    selected_slot_codes, unit_type, units_count, total_price_som, saved_som, qr_code_hash, pin_code) VALUES
('c0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'd0000000-0000-0000-0000-000000000001',
 'Швейный цех "Айпери"', '+996 550 123 456', 'ул. Мамбетова, 24/1', 42.8712, 74.6394, ST_SetSRID(ST_MakePoint(74.6394, 42.8712), 4326),
 ARRAY['A1','A2'], 'bags', 7, 850, 450, 'seed-qr-aiperi', '4829'),
('c0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003', 'd0000000-0000-0000-0000-000000000002',
 'Цех "Bishkek Fashion"', '+996 555 901 234', 'ж/м Ак-Босого, 17', 42.8650, 74.5200, ST_SetSRID(ST_MakePoint(74.5200, 42.8650), 4326),
 ARRAY['A1'], 'rolls', 8, 450, 850, 'seed-qr-fashion', '3190')
ON CONFLICT (id) DO NOTHING;

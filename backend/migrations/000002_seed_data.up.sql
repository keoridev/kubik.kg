-- 000002_seed_data.up.sql

-- 1. Destinations in Bishkek
INSERT INTO destinations (id, name, short_name, address, hub_type, location, operating_hours, cutoff_time)
VALUES 
('wb_abakan', 'СЦ Wildberries (ул. Абаканская, 121)', 'СЦ Wildberries', 'г. Бишкек, ул. Абаканская, 121', 'marketplace', ST_SetSRID(ST_MakePoint(74.4921, 42.8763), 4326), 'Круглосуточно (24/7)', 'Выезд каждые 40 мин'),
('dordoi', 'Рынок Дордой', 'Дордой (Север)', 'Объездная трасса, Северная стоянка, Проход Кожа', 'market', ST_SetSRID(ST_MakePoint(74.6289, 42.9421), 4326), '06:00 – 16:00', 'Опт и Карго'),
('madina', 'Рынок Мадина (ткани)', 'Мадина Ткани', 'ул. Менделеева / просп. Чуй', 'market', ST_SetSRID(ST_MakePoint(74.6394, 42.8752), 4326), '08:00 – 17:00', 'Ткани и фурнитура'),
('fulfillment', 'Фулфилмент-центры', 'Склады партнеров', 'г. Бишкек, ул. Матросова, 1А', 'cargo_hub', ST_SetSRID(ST_MakePoint(74.6152, 42.8598), 4326), '09:00 – 19:00', 'Склады партнеров')
ON CONFLICT (id) DO NOTHING;

-- 2. Pickup Zones (Районы швейных цехов в Бишкеке)
INSERT INTO pickup_zones (id, name, district, estimated_minutes, active_workshops)
VALUES
('vostok_5', 'Восток-5', 'Свердловский район', 15, 42),
('tec_area', 'Район ТЭЦ', 'Свердловский район', 20, 68),
('tunguch', 'мкр. Тунгуч', 'Октябрьский район', 25, 35),
('alamedin_1', 'Аламедин-1', 'Свердловский район', 20, 51),
('ak_orgo', 'ж/м Ак-Орго', 'Ленинский район', 30, 29),
('kyzyl_asker', 'Кызыл-Аскер', 'Первомайский район', 25, 38)
ON CONFLICT (id) DO NOTHING;

-- 3. Trucks
INSERT INTO trucks (id, model, plate_number, capacity_slots, driver_name, driver_phone, driver_rating)
VALUES
('a1111111-1111-1111-1111-111111111111', 'Hyundai Porter II', '01KG 774 AB', 6, 'Азамат К.', '+996 702 119 448', 4.90),
('b2222222-2222-2222-2222-222222222222', 'Hyundai Porter II', '01KG 903 ABG', 6, 'Кайрат О.', '+996 700 992 110', 4.85),
('c3333333-3333-3333-3333-333333333333', 'Hyundai Porter II', '08KG 345 BB', 6, 'Эрмек Т.', '+996 555 123 456', 4.95)
ON CONFLICT (plate_number) DO NOTHING;

-- 4. Batch Trips
INSERT INTO batch_trips (id, truck_id, origin_corridor, destination_hub_id, departure_time, status, total_slots, base_slot_price_som)
VALUES
('BATCH-402', 'a1111111-1111-1111-1111-111111111111', 'Восток-5 ➔ ТЭЦ ➔ Аламедин-1', 'wb_abakan', NOW() + INTERVAL '18 minutes', 'gathering', 6, 450),
('BATCH-405', 'b2222222-2222-2222-2222-222222222222', 'Ак-Орго ➔ Кызыл-Аскер ➔ Запад', 'dordoi', NOW() + INTERVAL '35 minutes', 'gathering', 6, 400),
('BATCH-410', 'c3333333-3333-3333-3333-333333333333', 'мкр. Тунгуч ➔ Восток-5', 'madina', NOW() + INTERVAL '45 minutes', 'gathering', 6, 450)
ON CONFLICT (id) DO NOTHING;

-- 5. Cargo Slots for BATCH-402 (Hyundai Porter 6 slots: A1, A2 cabin; B1, B2 center; C1, C2 rear LIFO)
INSERT INTO cargo_slots (trip_id, slot_code, position, status, base_price_som, occupied_by)
VALUES
('BATCH-402', 'A1', 'front_cabin', 'occupied', 450, 'Цех Айпери • ТЭЦ'),
('BATCH-402', 'A2', 'front_cabin', 'occupied', 450, 'Цех Айпери • ТЭЦ'),
('BATCH-402', 'B1', 'center', 'available', 450, NULL),
('BATCH-402', 'B2', 'center', 'available', 450, NULL),
('BATCH-402', 'C1', 'rear_doors', 'available', 500, NULL),
('BATCH-402', 'C2', 'rear_doors', 'available', 500, NULL)
ON CONFLICT (trip_id, slot_code) DO NOTHING;

-- Slots for BATCH-405
INSERT INTO cargo_slots (trip_id, slot_code, position, status, base_price_som, occupied_by)
VALUES
('BATCH-405', 'A1', 'front_cabin', 'occupied', 400, 'Цех Ак-Орго №4'),
('BATCH-405', 'A2', 'front_cabin', 'occupied', 400, 'Цех Ак-Орго №4'),
('BATCH-405', 'B1', 'center', 'occupied', 400, 'Швейка Кызыл-Аскер'),
('BATCH-405', 'B2', 'center', 'occupied', 400, 'Швейка Кызыл-Аскер'),
('BATCH-405', 'C1', 'rear_doors', 'available', 450, NULL),
('BATCH-405', 'C2', 'rear_doors', 'available', 450, NULL)
ON CONFLICT (trip_id, slot_code) DO NOTHING;

-- Slots for BATCH-410
INSERT INTO cargo_slots (trip_id, slot_code, position, status, base_price_som, occupied_by)
VALUES
('BATCH-410', 'A1', 'front_cabin', 'occupied', 450, 'Цех Тунгуч Ткани'),
('BATCH-410', 'A2', 'front_cabin', 'occupied', 450, 'Цех Тунгуч Ткани'),
('BATCH-410', 'B1', 'center', 'occupied', 450, 'WB StyleKG'),
('BATCH-410', 'B2', 'center', 'available', 450, NULL),
('BATCH-410', 'C1', 'rear_doors', 'available', 500, NULL),
('BATCH-410', 'C2', 'rear_doors', 'available', 500, NULL)
ON CONFLICT (trip_id, slot_code) DO NOTHING;

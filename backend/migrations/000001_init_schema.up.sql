-- 000001_init_schema.up.sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE destinations (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    short_name VARCHAR(128) NOT NULL,
    address VARCHAR(255) NOT NULL,
    hub_type VARCHAR(64) NOT NULL,
    location GEOMETRY(Point, 4326),
    operating_hours VARCHAR(128) NOT NULL,
    cutoff_time VARCHAR(128) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE pickup_zones (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(128) NOT NULL,
    district VARCHAR(128) NOT NULL,
    estimated_minutes INT NOT NULL DEFAULT 15,
    active_workshops INT NOT NULL DEFAULT 0,
    boundary GEOMETRY(Polygon, 4326)
);

CREATE TABLE trucks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    model VARCHAR(128) NOT NULL,
    plate_number VARCHAR(32) NOT NULL UNIQUE,
    capacity_slots INT NOT NULL DEFAULT 6,
    driver_name VARCHAR(128) NOT NULL,
    driver_phone VARCHAR(32) NOT NULL,
    driver_rating NUMERIC(3,2) NOT NULL DEFAULT 4.90,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE batch_trips (
    id VARCHAR(64) PRIMARY KEY,
    truck_id UUID NOT NULL REFERENCES trucks(id),
    origin_corridor VARCHAR(255) NOT NULL,
    destination_hub_id VARCHAR(64) NOT NULL REFERENCES destinations(id),
    departure_time TIMESTAMP WITH TIME ZONE NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'gathering', -- gathering, on_the_way, completed, cancelled
    total_slots INT NOT NULL DEFAULT 6,
    base_slot_price_som INT NOT NULL DEFAULT 450,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id VARCHAR(64) NOT NULL REFERENCES batch_trips(id),
    workshop_name VARCHAR(255) NOT NULL,
    contact_phone VARCHAR(32) NOT NULL,
    pickup_address VARCHAR(255) NOT NULL,
    pickup_district VARCHAR(128) NOT NULL,
    pickup_coordinates GEOMETRY(Point, 4326),
    cargo_unit_type VARCHAR(32) NOT NULL, -- bags, boxes, rolls
    cargo_units_count INT NOT NULL,
    total_price_som INT NOT NULL,
    saved_som INT NOT NULL,
    escrow_pin VARCHAR(4) NOT NULL,
    payment_method VARCHAR(32) NOT NULL, -- mbank, elqr
    payment_status VARCHAR(32) NOT NULL DEFAULT 'escrow_held', -- pending, escrow_held, released, refunded
    status VARCHAR(32) NOT NULL DEFAULT 'confirmed', -- confirmed, loaded, in_transit, delivered
    driver_scanned_at TIMESTAMP WITH TIME ZONE,
    cargo_photo_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE cargo_slots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id VARCHAR(64) NOT NULL REFERENCES batch_trips(id) ON DELETE CASCADE,
    slot_code VARCHAR(8) NOT NULL, -- A1, A2, B1, B2, C1, C2
    position VARCHAR(32) NOT NULL, -- front_cabin, center, rear_doors
    status VARCHAR(32) NOT NULL DEFAULT 'available', -- available, reserved, occupied
    base_price_som INT NOT NULL, -- 450 or 500 (LIFO)
    occupied_by VARCHAR(255),
    booking_id UUID REFERENCES bookings(id) ON DELETE SET NULL,
    version INT NOT NULL DEFAULT 1,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT unique_trip_slot UNIQUE(trip_id, slot_code)
);

CREATE INDEX idx_cargo_slots_trip_id ON cargo_slots(trip_id);
CREATE INDEX idx_cargo_slots_status ON cargo_slots(status);
CREATE INDEX idx_batch_trips_status ON batch_trips(status);
CREATE INDEX idx_batch_trips_departure ON batch_trips(departure_time);
CREATE INDEX idx_bookings_trip_id ON bookings(trip_id);
CREATE INDEX idx_bookings_pin ON bookings(escrow_pin);

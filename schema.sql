-- ============================================================
-- Comic-Con India — Multi-Zone Event Parking System
-- Database Schema (MySQL / MariaDB compatible)
-- ============================================================

-- ------------------------------------------------------------
-- 1. VEHICLE CATEGORIES
--    bike, car, suv, cab, ev
-- ------------------------------------------------------------
CREATE TABLE vehicle_categories (
    id              INT             AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(50)     NOT NULL UNIQUE,          -- e.g. 'Bike', 'Car', 'SUV', 'Cab', 'EV'
    description     VARCHAR(255),
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- 2. VEHICLES
--    One row per unique vehicle (plate number).
--    A vehicle can visit the venue many times (multiple sessions).
-- ------------------------------------------------------------
CREATE TABLE vehicles (
    id                  INT             AUTO_INCREMENT PRIMARY KEY,
    license_plate       VARCHAR(20)     NOT NULL UNIQUE,
    vehicle_category_id INT             NOT NULL,
    owner_name          VARCHAR(100),
    contact_number      VARCHAR(15),
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_vehicles_category
        FOREIGN KEY (vehicle_category_id) REFERENCES vehicle_categories (id)
);

-- ------------------------------------------------------------
-- 3. PARKING SPOT CATEGORIES
--    general, cosplayer_props, exhibitor, creator, vip, staff,
--    ev_charging
-- ------------------------------------------------------------
CREATE TABLE parking_spot_categories (
    id              INT             AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(50)     NOT NULL UNIQUE,          -- e.g. 'General', 'VIP', 'EV Charging'
    description     VARCHAR(255),
    is_reserved     BOOLEAN         NOT NULL DEFAULT FALSE,   -- TRUE for restricted categories
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- 4. PARKING ZONES / LEVELS
--    The venue's parking facility is divided into zones,
--    each zone can have multiple levels.
-- ------------------------------------------------------------
CREATE TABLE parking_zones (
    id              INT             AUTO_INCREMENT PRIMARY KEY,
    zone_name       VARCHAR(50)     NOT NULL UNIQUE,          -- e.g. 'Zone A', 'Zone B'
    description     VARCHAR(255),
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE parking_levels (
    id              INT             AUTO_INCREMENT PRIMARY KEY,
    parking_zone_id INT             NOT NULL,
    level_name      VARCHAR(50)     NOT NULL,                 -- e.g. 'Ground', 'Level 1'
    description     VARCHAR(255),
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_levels_zone
        FOREIGN KEY (parking_zone_id) REFERENCES parking_zones (id),

    CONSTRAINT uq_zone_level
        UNIQUE (parking_zone_id, level_name)
);

-- ------------------------------------------------------------
-- 5. PARKING SPOTS
--    Each spot belongs to a level (and therefore a zone).
--    Each spot has a category and is sized for a vehicle category.
-- ------------------------------------------------------------
CREATE TABLE parking_spots (
    id                      INT             AUTO_INCREMENT PRIMARY KEY,
    spot_number             VARCHAR(20)     NOT NULL,
    parking_level_id        INT             NOT NULL,
    vehicle_category_id     INT             NOT NULL,             -- which vehicle type fits here
    spot_category_id        INT             NOT NULL,             -- general / vip / ev_charging …
    is_available            BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at              DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_spots_level
        FOREIGN KEY (parking_level_id) REFERENCES parking_levels (id),

    CONSTRAINT fk_spots_vehicle_category
        FOREIGN KEY (vehicle_category_id) REFERENCES vehicle_categories (id),

    CONSTRAINT fk_spots_spot_category
        FOREIGN KEY (spot_category_id) REFERENCES parking_spot_categories (id),

    CONSTRAINT uq_level_spot
        UNIQUE (parking_level_id, spot_number)
);

-- ------------------------------------------------------------
-- 6. PARKING SESSIONS
--    Tracks every vehicle visit — entry time, exit time,
--    the spot that was assigned.
--    One vehicle → many sessions (across different days).
--    One spot    → many sessions (reused over time).
-- ------------------------------------------------------------
CREATE TABLE parking_sessions (
    id                  INT             AUTO_INCREMENT PRIMARY KEY,
    vehicle_id          INT             NOT NULL,
    parking_spot_id     INT             NOT NULL,
    entry_time          DATETIME        NOT NULL,
    exit_time           DATETIME        NULL,                     -- NULL while vehicle is still parked
    status              ENUM('ACTIVE', 'COMPLETED')
                                        NOT NULL DEFAULT 'ACTIVE',
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_sessions_vehicle
        FOREIGN KEY (vehicle_id)    REFERENCES vehicles (id),

    CONSTRAINT fk_sessions_spot
        FOREIGN KEY (parking_spot_id) REFERENCES parking_spots (id)
);

-- ------------------------------------------------------------
-- 7. PARKING TICKETS
--    Issued at entry; linked 1-to-1 with a parking session.
-- ------------------------------------------------------------
CREATE TABLE parking_tickets (
    id                  INT             AUTO_INCREMENT PRIMARY KEY,
    ticket_number       VARCHAR(30)     NOT NULL UNIQUE,
    parking_session_id  INT             NOT NULL UNIQUE,          -- one ticket per session
    issued_at           DATETIME        NOT NULL,
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_tickets_session
        FOREIGN KEY (parking_session_id) REFERENCES parking_sessions (id)
);

-- ------------------------------------------------------------
-- 8. PAYMENTS
--    Recorded when a vehicle exits and the fee is settled.
--    Linked 1-to-1 with a parking session.
-- ------------------------------------------------------------
CREATE TABLE payments (
    id                  INT             AUTO_INCREMENT PRIMARY KEY,
    parking_session_id  INT             NOT NULL UNIQUE,
    amount              DECIMAL(10, 2)  NOT NULL,
    payment_method      ENUM('CASH', 'CARD', 'UPI', 'WALLET')
                                        NOT NULL,
    payment_status      ENUM('PENDING', 'COMPLETED', 'FAILED')
                                        NOT NULL DEFAULT 'PENDING',
    paid_at             DATETIME        NULL,
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_payments_session
        FOREIGN KEY (parking_session_id) REFERENCES parking_sessions (id)
);

-- ============================================================
-- INDEXES (for common query patterns)
-- ============================================================
CREATE INDEX idx_vehicles_plate          ON vehicles (license_plate);
CREATE INDEX idx_spots_availability      ON parking_spots (is_available);
CREATE INDEX idx_sessions_vehicle        ON parking_sessions (vehicle_id);
CREATE INDEX idx_sessions_spot           ON parking_sessions (parking_spot_id);
CREATE INDEX idx_sessions_status         ON parking_sessions (status);
CREATE INDEX idx_sessions_entry          ON parking_sessions (entry_time);
CREATE INDEX idx_payments_status         ON payments (payment_status);

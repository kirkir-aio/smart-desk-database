CREATE DATABASE IF NOT EXISTS smart_desk_db
    CHARACTER SET utf8mb4
    COLLATE = utf8mb4_0900_ai_ci;

USE smart_desk_db;

-- 1. Item categories
CREATE TABLE category (
    category_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,
    parent_category_id BIGINT UNSIGNED NULL,

    PRIMARY KEY (category_id),
    UNIQUE KEY uq_category_name (category_name),

    CONSTRAINT fk_category_parent
        FOREIGN KEY (parent_category_id)
        REFERENCES category (category_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- 2. Desk drawers
CREATE TABLE drawer (
    drawer_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    drawer_name VARCHAR(100) NOT NULL,
    tare_weight_g INT NOT NULL DEFAULT 0,
    max_content_weight_g INT NOT NULL,
    current_content_weight_g INT NOT NULL DEFAULT 0,

    PRIMARY KEY (drawer_id),
    UNIQUE KEY uq_drawer_name (drawer_name),

    CONSTRAINT chk_drawer_weights
        CHECK (
            tare_weight_g >= 0
            AND max_content_weight_g > 0
            AND current_content_weight_g >= 0
        )
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- 3. Items tracked by the system
CREATE TABLE item (
    item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    item_name VARCHAR(100) NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,
    rfid_tag VARCHAR(64) NULL,
    item_weight_g INT NULL,
    item_weight_source ENUM('sensor_delta', 'manual') NULL,
    item_weight_confidence DECIMAL(5,4) NULL,

    PRIMARY KEY (item_id),
    UNIQUE KEY uq_item_rfid (rfid_tag),
    KEY idx_item_category (category_id),

    CONSTRAINT fk_item_category
        FOREIGN KEY (category_id)
        REFERENCES category (category_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_item_weight
        CHECK (
            item_weight_g IS NULL
            OR item_weight_g >= 0
        ),

    CONSTRAINT chk_item_weight_confidence
        CHECK (
            item_weight_confidence IS NULL
            OR (
                item_weight_confidence >= 0
                AND item_weight_confidence <= 1
            )
        )
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- 4. Append-only event journal
CREATE TABLE item_event (
    event_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    item_id BIGINT UNSIGNED NOT NULL,
    drawer_id BIGINT UNSIGNED NOT NULL,
    event_type ENUM('placed', 'removed') NOT NULL,
    occurred_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    content_weight_before_g INT NOT NULL,
    content_weight_after_g INT NOT NULL,

    content_weight_delta_g INT
        GENERATED ALWAYS AS (
            content_weight_after_g - content_weight_before_g
        ) VIRTUAL,

    event_confidence DECIMAL(5,4) NOT NULL,
    sensor_payload JSON NULL,

    PRIMARY KEY (event_id),
    KEY idx_event_item_time (item_id, occurred_at),
    KEY idx_event_drawer_time (drawer_id, occurred_at),
    KEY idx_event_type_time (event_type, occurred_at),

    CONSTRAINT fk_event_item
        FOREIGN KEY (item_id)
        REFERENCES item (item_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_event_drawer
        FOREIGN KEY (drawer_id)
        REFERENCES drawer (drawer_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_event_weight_before
        CHECK (content_weight_before_g >= 0),

    CONSTRAINT chk_event_weight_after
        CHECK (content_weight_after_g >= 0),

    CONSTRAINT chk_event_confidence
        CHECK (
            event_confidence >= 0
            AND event_confidence <= 1
        )
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- 5. Current location of each item
CREATE TABLE current_item_state (
    item_id BIGINT UNSIGNED NOT NULL,
    drawer_id BIGINT UNSIGNED NULL,
    updated_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6)
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (item_id),
    KEY idx_current_state_drawer (drawer_id),

    CONSTRAINT fk_current_state_item
        FOREIGN KEY (item_id)
        REFERENCES item (item_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_current_state_drawer
        FOREIGN KEY (drawer_id)
        REFERENCES drawer (drawer_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- 6. Archive for old event records
CREATE TABLE item_event_archive (
    event_id BIGINT UNSIGNED NOT NULL,
    item_id BIGINT UNSIGNED NOT NULL,
    drawer_id BIGINT UNSIGNED NOT NULL,
    event_type ENUM('placed', 'removed') NOT NULL,
    occurred_at DATETIME(6) NOT NULL,

    content_weight_before_g INT NOT NULL,
    content_weight_after_g INT NOT NULL,
    content_weight_delta_g INT NOT NULL,

    event_confidence DECIMAL(5,4) NOT NULL,
    sensor_payload JSON NULL,
    archived_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (event_id),
    KEY idx_archive_item_time (item_id, occurred_at),
    KEY idx_archive_drawer_time (drawer_id, occurred_at),

    CONSTRAINT chk_archive_weight_before
        CHECK (content_weight_before_g >= 0),

    CONSTRAINT chk_archive_weight_after
        CHECK (content_weight_after_g >= 0),

    CONSTRAINT chk_archive_confidence
        CHECK (
            event_confidence >= 0
            AND event_confidence <= 1
        )
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
  
USE smart_desk_db;

SHOW TABLES;
DESCRIBE item_event;
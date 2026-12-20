USE smart_desk_db;

DROP TRIGGER IF EXISTS trg_item_event_after_insert;

DELIMITER //
CREATE TRIGGER trg_item_event_after_insert
AFTER INSERT ON item_event
FOR EACH ROW
BEGIN

    -- Update the current content weight of the drawer
    UPDATE drawer
    SET current_content_weight_g = NEW.content_weight_after_g
    WHERE drawer_id = NEW.drawer_id;

    IF NEW.event_type = 'placed' THEN

        -- The item is now inside this drawer
        INSERT INTO current_item_state (
            item_id,
            drawer_id,
            updated_at
        ) VALUES (
            NEW.item_id,
            NEW.drawer_id,
            NEW.occurred_at
        )
        ON DUPLICATE KEY UPDATE
            drawer_id = NEW.drawer_id,
            updated_at = NEW.occurred_at;

        -- Derive the item weight only from a confident placement event
        IF NEW.event_confidence >= 0.9
           AND NEW.content_weight_delta_g > 0 THEN

            UPDATE item
            SET
                item_weight_g = NEW.content_weight_delta_g,
                item_weight_source = 'sensor_delta',
                item_weight_confidence = NEW.event_confidence
            WHERE item_id = NEW.item_id;

        END IF;

    ELSE

        -- The item is now outside the desk
        INSERT INTO current_item_state (
            item_id,
            drawer_id,
            updated_at
        ) VALUES (
            NEW.item_id,
            NULL,
            NEW.occurred_at
        )
        ON DUPLICATE KEY UPDATE
            drawer_id = NULL,
            updated_at = NEW.occurred_at;

    END IF;

END //
DELIMITER ;

SHOW TRIGGERS;

INSERT INTO item_event (
    item_id,
    drawer_id,
    event_type,
    content_weight_before_g,
    content_weight_after_g,
    event_confidence,
    sensor_payload
) VALUES (
    3,
    1,
    'placed',
    0,
    65,
    0.9700,
    JSON_OBJECT(
        'device_id', 'drawer-01',
        'sensor_type', 'load_cell'
    )
);

-- 1. The event itself, including the generated weight difference
SELECT
    event_id,
    item_id,
    drawer_id,
    event_type,
    content_weight_before_g,
    content_weight_after_g,
    content_weight_delta_g,
    event_confidence
FROM item_event
WHERE item_id = 3;


-- 2. The derived item weight
SELECT
    item_id,
    item_name,
    item_weight_g,
    item_weight_source,
    item_weight_confidence
FROM item
WHERE item_id = 3;


-- 3. The current item location
SELECT
    item_id,
    drawer_id,
    updated_at
FROM current_item_state
WHERE item_id = 3;


-- 4. The current drawer weight
SELECT
    drawer_id,
    drawer_name,
    current_content_weight_g
FROM drawer
WHERE drawer_id = 1;

SELECT * FROM v_current_drawer_contents
WHERE drawer_id = 1;


-- Place the blue pen into drawer 1
INSERT INTO item_event (
    item_id,
    drawer_id,
    event_type,
    content_weight_before_g,
    content_weight_after_g,
    event_confidence,
    sensor_payload
) VALUES (
    1,
    1,
    'placed',
    65,
    85,
    0.9900,
    JSON_OBJECT(
        'device_id', 'drawer-01',
        'sensor_type', 'load_cell'
    )
);

-- Remove the house keys from drawer 1
INSERT INTO item_event (
    item_id,
    drawer_id,
    event_type,
    content_weight_before_g,
    content_weight_after_g,
    event_confidence,
    sensor_payload
) VALUES (
    3,
    1,
    'removed',
    85,
    20,
    0.9900,
    JSON_OBJECT(
        'device_id', 'drawer-01',
        'sensor_type', 'load_cell'
    )
);

SELECT
    event_id,
    item_id,
    drawer_id,
    event_type,
    content_weight_before_g,
    content_weight_after_g,
    content_weight_delta_g,
    event_confidence
FROM item_event
ORDER BY event_id;

SELECT
    i.item_id,
    i.item_name,
    i.item_weight_g,
    i.item_weight_source,
    s.drawer_id
FROM item AS i
INNER JOIN current_item_state AS s
    ON i.item_id = s.item_id
WHERE i.item_id IN (1, 3)
ORDER BY i.item_id;

SELECT * FROM v_drawer_statistics
WHERE drawer_id = 1;

SELECT * FROM v_current_drawer_contents
WHERE drawer_id = 1;
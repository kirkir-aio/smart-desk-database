USE smart_desk_db;

DROP PROCEDURE IF EXISTS move_item;

DELIMITER //
CREATE PROCEDURE move_item (
    IN p_item_id BIGINT UNSIGNED,
    IN p_to_drawer_id BIGINT UNSIGNED,
    IN p_from_weight_after_g INT,
    IN p_to_weight_after_g INT,
    IN p_event_confidence DECIMAL(5,4)
)
BEGIN
    DECLARE v_from_drawer_id BIGINT UNSIGNED DEFAULT NULL;
    DECLARE v_from_weight_before_g INT DEFAULT NULL;
    DECLARE v_to_weight_before_g INT DEFAULT NULL;

    -- Any SQL error rolls back the complete move operation
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Lock the item's current location
    SELECT drawer_id
    INTO v_from_drawer_id
    FROM current_item_state
    WHERE item_id = p_item_id
    FOR UPDATE;

    IF v_from_drawer_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Item does not exist or is outside the desk';
    END IF;

    IF v_from_drawer_id = p_to_drawer_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'The item is already in the target drawer';
    END IF;

    -- Lock and read the source drawer
    SELECT current_content_weight_g
    INTO v_from_weight_before_g
    FROM drawer
    WHERE drawer_id = v_from_drawer_id
    FOR UPDATE;

    -- Lock and read the target drawer
    SELECT current_content_weight_g
    INTO v_to_weight_before_g
    FROM drawer
    WHERE drawer_id = p_to_drawer_id
    FOR UPDATE;

    IF v_to_weight_before_g IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Target drawer does not exist';
    END IF;

    IF p_from_weight_after_g < 0 OR p_to_weight_after_g < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Drawer content weight cannot be negative';
    END IF;

    IF p_event_confidence < 0 OR p_event_confidence > 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Event confidence must be between 0 and 1';
    END IF;

    -- Remove the item from its current drawer
    INSERT INTO item_event (
        item_id,
        drawer_id,
        event_type,
        content_weight_before_g,
        content_weight_after_g,
        event_confidence,
        sensor_payload
    ) VALUES (
        p_item_id,
        v_from_drawer_id,
        'removed',
        v_from_weight_before_g,
        p_from_weight_after_g,
        p_event_confidence,
        JSON_OBJECT('operation', 'move_item')
    );

    -- Place the item into the target drawer
    INSERT INTO item_event (
        item_id,
        drawer_id,
        event_type,
        content_weight_before_g,
        content_weight_after_g,
        event_confidence,
        sensor_payload
    ) VALUES (
        p_item_id,
        p_to_drawer_id,
        'placed',
        v_to_weight_before_g,
        p_to_weight_after_g,
        p_event_confidence,
        JSON_OBJECT('operation', 'move_item')
    );

    COMMIT;

    SELECT
        'Item moved successfully' AS result,
        p_item_id AS item_id,
        v_from_drawer_id AS from_drawer_id,
        p_to_drawer_id AS to_drawer_id;

END //
DELIMITER ;

SHOW PROCEDURE STATUS
WHERE Db = 'smart_desk_db'
  AND Name = 'move_item';
  
CALL move_item(
    1,      -- item_id: Blue Pen
    2,      -- target drawer
    0,      -- source drawer weight after removal
    20,     -- target drawer weight after placement
    0.9900  -- event confidence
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
WHERE item_id = 1
ORDER BY event_id;

SELECT
    item_id,
    drawer_id,
    updated_at
FROM current_item_state
WHERE item_id = 1;

SELECT * FROM v_drawer_statistics
WHERE drawer_id IN (1, 2)
ORDER BY drawer_id;

SELECT * FROM v_current_drawer_contents
WHERE drawer_id = 2;
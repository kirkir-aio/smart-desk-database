USE smart_desk_db;

DROP PROCEDURE IF EXISTS lookup_item;
DROP PROCEDURE IF EXISTS get_drawer_event_stats;

DELIMITER //
-- Find an item and its current location
CREATE PROCEDURE lookup_item (
    IN p_item_id BIGINT UNSIGNED
)
BEGIN
    DECLARE v_item_name VARCHAR(100);
    DECLARE v_category_name VARCHAR(100);
    DECLARE v_location VARCHAR(100);
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = FALSE;

    SELECT
        i.item_name,
        c.category_name,
        COALESCE(d.drawer_name, 'Outside the desk')
    INTO
        v_item_name,
        v_category_name,
        v_location
    FROM item AS i
    INNER JOIN category AS c
        ON i.category_id = c.category_id
    LEFT JOIN current_item_state AS s
        ON i.item_id = s.item_id
    LEFT JOIN drawer AS d
        ON s.drawer_id = d.drawer_id
    WHERE i.item_id = p_item_id;

    IF v_found THEN
        SELECT
            p_item_id AS item_id,
            v_item_name AS item_name,
            v_category_name AS category_name,
            v_location AS current_location;
    ELSE
        SELECT
            p_item_id AS item_id,
            'Item not found' AS message;
    END IF;

END //

-- Count placement and removal events using a cursor
CREATE PROCEDURE get_drawer_event_stats (
    IN p_drawer_id BIGINT UNSIGNED
)
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_event_type VARCHAR(10);
    DECLARE v_total_events INT DEFAULT 0;
    DECLARE v_placed_events INT DEFAULT 0;
    DECLARE v_removed_events INT DEFAULT 0;

    DECLARE event_cursor CURSOR FOR
        SELECT event_type
        FROM item_event
        WHERE drawer_id = p_drawer_id
        ORDER BY event_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    OPEN event_cursor;

    read_events: LOOP
        FETCH event_cursor INTO v_event_type;

        IF v_done THEN
            LEAVE read_events;
        END IF;

        SET v_total_events = v_total_events + 1;

        IF v_event_type = 'placed' THEN
            SET v_placed_events = v_placed_events + 1;

        ELSEIF v_event_type = 'removed' THEN
            SET v_removed_events = v_removed_events + 1;

        END IF;
    END LOOP;

    CLOSE event_cursor;

    SELECT
        p_drawer_id AS drawer_id,
        v_total_events AS total_events,
        v_placed_events AS placed_events,
        v_removed_events AS removed_events;

END //
DELIMITER ;

SHOW PROCEDURE STATUS
WHERE Db = 'smart_desk_db';

CALL lookup_item(1);
CALL lookup_item(999);
CALL get_drawer_event_stats(1);

SELECT
    drawer_id,
    COUNT(*) AS total_events,
    SUM(CASE WHEN event_type = 'placed' THEN 1 ELSE 0 END)
        AS placed_events,
    SUM(CASE WHEN event_type = 'removed' THEN 1 ELSE 0 END)
        AS removed_events
FROM item_event
WHERE drawer_id = 1
GROUP BY drawer_id;

CALL get_drawer_event_stats(2);
USE smart_desk_db;

DROP PROCEDURE IF EXISTS archive_old_events;

DELIMITER //
CREATE PROCEDURE archive_old_events ()
BEGIN
    DECLARE v_archived_rows INT DEFAULT 0;
    DECLARE v_deleted_rows INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Copy old events, avoiding duplicate archive records
    INSERT INTO item_event_archive (
        event_id,
        item_id,
        drawer_id,
        event_type,
        occurred_at,
        content_weight_before_g,
        content_weight_after_g,
        content_weight_delta_g,
        event_confidence,
        sensor_payload
    )
    SELECT
        e.event_id,
        e.item_id,
        e.drawer_id,
        e.event_type,
        e.occurred_at,
        e.content_weight_before_g,
        e.content_weight_after_g,
        e.content_weight_delta_g,
        e.event_confidence,
        e.sensor_payload
    FROM item_event AS e
    WHERE e.occurred_at < DATE_SUB(NOW(), INTERVAL 6 MONTH)
      AND NOT EXISTS (
          SELECT 1
          FROM item_event_archive AS a
          WHERE a.event_id = e.event_id
      );

    SET v_archived_rows = ROW_COUNT();

    -- Delete only old events that are safely present in the archive
    DELETE e
    FROM item_event AS e
    INNER JOIN item_event_archive AS a
        ON e.event_id = a.event_id
    WHERE e.occurred_at < DATE_SUB(NOW(), INTERVAL 6 MONTH);

    SET v_deleted_rows = ROW_COUNT();

    COMMIT;

    SELECT
        v_archived_rows AS archived_rows,
        v_deleted_rows AS deleted_rows;

END //
DELIMITER ;

-- Automatically run the retention procedure every day
DROP EVENT IF EXISTS evt_daily_archive;

CREATE EVENT evt_daily_archive
ON SCHEDULE EVERY 1 DAY
DO
    CALL archive_old_events();
    
SHOW EVENTS FROM smart_desk_db;

SHOW VARIABLES LIKE 'event_scheduler';

INSERT INTO item_event (
    item_id,
    drawer_id,
    event_type,
    occurred_at,
    content_weight_before_g,
    content_weight_after_g,
    event_confidence,
    sensor_payload
) VALUES (
    2,
    3,
    'placed',
    DATE_SUB(NOW(), INTERVAL 7 MONTH),
    0,
    250,
    0.9500,
    JSON_OBJECT(
        'device_id', 'drawer-03',
        'test_case', 'retention_demo'
    )
);

SELECT COUNT(*) AS active_events_before FROM item_event;

CALL archive_old_events();

SELECT COUNT(*) AS active_events_after
FROM item_event;

SELECT
    event_id,
    item_id,
    drawer_id,
    event_type,
    occurred_at,
    content_weight_delta_g,
    archived_at
FROM item_event_archive;

SELECT * FROM item_event
WHERE occurred_at < DATE_SUB(NOW(), INTERVAL 6 MONTH);

CALL lookup_item(2);
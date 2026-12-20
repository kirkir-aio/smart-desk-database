USE smart_desk_db;

-- 1. Place House Keys into drawer 1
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


-- 2. Place Blue Pen into drawer 1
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


-- 3. Remove House Keys from drawer 1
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


-- 4. Move Blue Pen from drawer 1 to drawer 2
CALL move_item(
    1,
    2,
    0,
    20,
    0.9900
);


-- 5. Insert an event older than six months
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


-- 6. Archive the old event
CALL archive_old_events();


-- Verification queries
SELECT *
FROM v_current_drawer_contents
ORDER BY drawer_id, item_id;

SELECT *
FROM v_drawer_statistics
ORDER BY drawer_id;

SELECT *
FROM item_event_archive;

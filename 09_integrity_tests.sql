USE smart_desk_db;

INSERT INTO category (
    category_id,
    category_name
) VALUES (
    1,
    'Duplicate Category'
);

INSERT INTO item (
    item_name,
    category_id,
    rfid_tag
) VALUES (
    'Duplicate Pen',
    2,
    'RFID-PEN-001'
);

INSERT INTO item (
    item_name,
    category_id
) VALUES (
    NULL,
    2
);

INSERT INTO item (
    item_name,
    category_id,
    item_weight_g
) VALUES (
    'Invalid Weight',
    2,
    -5
);

INSERT INTO item_event (
    item_id,
    drawer_id,
    event_type,
    content_weight_before_g,
    content_weight_after_g,
    event_confidence
) VALUES (
    1,
    2,
    'placed',
    20,
    40,
    1.2000
);

INSERT INTO item_event (
    item_id,
    drawer_id,
    event_type,
    content_weight_before_g,
    content_weight_after_g,
    event_confidence
) VALUES (
    999,
    2,
    'placed',
    0,
    10,
    0.9000
);

DELETE FROM category
WHERE category_id = 2;

SELECT * FROM v_high_capacity_drawers
WHERE drawer_id = 1;
UPDATE v_high_capacity_drawers
SET max_content_weight_g = 9000
WHERE drawer_id = 1;

SELECT *
FROM category
WHERE category_id = 1;

SELECT
    item_id,
    item_name,
    rfid_tag
FROM item
WHERE item_id = 1;

SELECT COUNT(*) AS active_event_count
FROM item_event;

SELECT
    drawer_id,
    max_content_weight_g
FROM drawer
WHERE drawer_id = 1;


START TRANSACTION;

INSERT INTO category (
    category_id,
    category_name
) VALUES (
    100,
    'Temporary Category'
);

INSERT INTO item (
    item_id,
    item_name,
    category_id,
    rfid_tag,
    item_weight_g,
    item_weight_source,
    item_weight_confidence
) VALUES (
    100,
    'Practice Item',
    100,
    'RFID-PRACTICE-100',
    50,
    'manual',
    0.8000
);

INSERT INTO current_item_state (
    item_id,
    drawer_id
) VALUES (
    100,
    NULL
);

UPDATE item
SET
    item_name = 'Updated Practice Item',
    item_weight_g = 60
WHERE item_id = 100;

SELECT
    item_id,
    item_name,
    item_weight_g
FROM item
WHERE item_id = 100;

DELETE FROM item
WHERE item_id = 100;

DELETE FROM category
WHERE category_id = 100;

SELECT COUNT(*) AS temporary_items_after_delete
FROM item
WHERE item_id = 100;

ROLLBACK;

SELECT COUNT(*) AS final_categories
FROM category;

SELECT COUNT(*) AS final_items
FROM item;

SELECT COUNT(*) AS temporary_items_after_rollback
FROM item
WHERE item_id = 100;
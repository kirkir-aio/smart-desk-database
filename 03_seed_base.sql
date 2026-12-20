USE smart_desk_db;

-- 1. Parent categories
INSERT INTO category (
    category_id,
    category_name,
    parent_category_id
) VALUES
    (1, 'Stationery', NULL),
    (3, 'Keys', NULL),
    (4, 'Snacks', NULL),
    (5, 'Accessories', NULL),
    (6, 'Electronics', NULL);


-- 2. Child category
INSERT INTO category (
    category_id,
    category_name,
    parent_category_id
) VALUES
    (2, 'Pens', 1);


-- 3. Drawers
INSERT INTO drawer (
    drawer_id,
    drawer_name,
    tare_weight_g,
    max_content_weight_g,
    current_content_weight_g
) VALUES
    (1, 'Top Left', 450, 10000, 0),
    (2, 'Top Right', 480, 8000, 0),
    (3, 'Bottom Left', 600, 15000, 0),
    (4, 'Bottom Right', 620, 12000, 0);


-- 4. Items
INSERT INTO item (
    item_id,
    item_name,
    category_id,
    rfid_tag,
    item_weight_g,
    item_weight_source,
    item_weight_confidence
) VALUES
    (1, 'Blue Pen', 2, 'RFID-PEN-001',
     20, 'manual', 1.0000),

    (2, 'Stapler', 1, 'RFID-STAPLER-001',
     250, 'manual', 1.0000),

    (3, 'House Keys', 3, 'RFID-KEYS-001',
     NULL, NULL, NULL),

    (4, 'Notebook', 1, 'RFID-NOTE-001',
     300, 'manual', 1.0000),

    (5, 'Chocolate Bar', 4, 'RFID-SNACK-001',
     50, 'manual', 1.0000),

    (6, 'USB Cable', 6, 'RFID-CABLE-001',
     NULL, NULL, NULL),

    (7, 'Scissors', 1, 'RFID-SCISSORS-001',
     120, 'manual', 1.0000),

    (8, 'Earphones', 5, NULL,
     NULL, NULL, NULL),

    (9, 'Red Pen', 2, 'RFID-PEN-002',
     18, 'manual', 1.0000),

    (10, 'Energy Bar', 4, NULL,
     NULL, NULL, NULL),

    (11, 'Charger', 6, 'RFID-CHARGER-001',
     180, 'manual', 1.0000),

    (12, 'Access Card', 5, 'RFID-CARD-001',
     15, 'manual', 1.0000);


-- 5. Initially every item is outside the desk
INSERT INTO current_item_state (item_id)
SELECT item_id
FROM item;

SELECT
    (SELECT COUNT(*) FROM category) AS categories,
    (SELECT COUNT(*) FROM drawer) AS drawers,
    (SELECT COUNT(*) FROM item) AS items,
    (SELECT COUNT(*) FROM current_item_state) AS item_states;
    
SELECT * FROM v_drawer_statistics
ORDER BY drawer_id;

SELECT * FROM v_high_capacity_drawers
ORDER BY drawer_id;

SELECT
    i.item_id,
    i.item_name,
    s.drawer_id
FROM item AS i
INNER JOIN current_item_state AS s
    ON i.item_id = s.item_id
ORDER BY i.item_id;
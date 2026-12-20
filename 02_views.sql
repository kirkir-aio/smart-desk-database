USE smart_desk_db;

-- 1. Current contents of all non-empty drawers
CREATE OR REPLACE VIEW v_current_drawer_contents AS
SELECT
    d.drawer_id,
    d.drawer_name,
    i.item_id,
    i.item_name,
    c.category_name,
    i.rfid_tag,
    i.item_weight_g,
    s.updated_at
FROM current_item_state AS s
INNER JOIN item AS i
    ON s.item_id = i.item_id
INNER JOIN category AS c
    ON i.category_id = c.category_id
INNER JOIN drawer AS d
    ON s.drawer_id = d.drawer_id;


-- 2. Statistics for every drawer, including empty drawers
CREATE OR REPLACE VIEW v_drawer_statistics AS
SELECT
    d.drawer_id,
    d.drawer_name,
    COUNT(s.item_id) AS item_count,
    d.current_content_weight_g,
    d.max_content_weight_g,
    ROUND(
        100.0 * d.current_content_weight_g / d.max_content_weight_g,
        2
    ) AS fill_percent
FROM drawer AS d
LEFT JOIN current_item_state AS s
    ON d.drawer_id = s.drawer_id
GROUP BY
    d.drawer_id,
    d.drawer_name,
    d.current_content_weight_g,
    d.max_content_weight_g;


-- 3. Simple updatable view for demonstrating WITH CHECK OPTION
CREATE OR REPLACE VIEW v_high_capacity_drawers AS
SELECT
    drawer_id,
    drawer_name,
    max_content_weight_g
FROM drawer
WHERE max_content_weight_g >= 10000
WITH CHECK OPTION;

USE smart_desk_db;
SHOW FULL TABLES
WHERE Table_type = 'VIEW';

SELECT * FROM v_drawer_statistics;
SELECT * FROM v_high_capacity_drawers;
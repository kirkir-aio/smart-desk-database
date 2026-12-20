USE smart_desk_db;

DROP TABLE IF EXISTS item_event_perf;

CREATE TABLE item_event_perf (
    event_id BIGINT UNSIGNED NOT NULL,
    item_id BIGINT UNSIGNED NOT NULL,
    drawer_id BIGINT UNSIGNED NOT NULL,
    event_type ENUM('placed', 'removed') NOT NULL,
    occurred_at DATETIME(6) NOT NULL,
    content_weight_before_g INT NOT NULL,
    content_weight_after_g INT NOT NULL,
    event_confidence DECIMAL(5,4) NOT NULL,

    PRIMARY KEY (event_id)
) ENGINE = InnoDB;


-- Generate 50,000 synthetic events
SET SESSION cte_max_recursion_depth = 60000;

INSERT INTO item_event_perf (
    event_id,
    item_id,
    drawer_id,
    event_type,
    occurred_at,
    content_weight_before_g,
    content_weight_after_g,
    event_confidence
)
WITH RECURSIVE sequence_numbers AS (
    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM sequence_numbers
    WHERE n < 50000
)
SELECT
    n AS event_id,
    1 + (n % 12) AS item_id,
    1 + (n % 4) AS drawer_id,
    IF(n % 2 = 0, 'placed', 'removed') AS event_type,
    DATE_SUB(
        NOW(6),
        INTERVAL (n % 31536000) SECOND
    ) AS occurred_at,
    100 + (n % 500) AS content_weight_before_g,
    100 + (n % 500)
        + IF(n % 2 = 0, 20, -10) AS content_weight_after_g,
    0.9000 AS event_confidence
FROM sequence_numbers;

SELECT COUNT(*) AS performance_rows
FROM item_event_perf;

EXPLAIN ANALYZE
SELECT
    event_id,
    occurred_at,
    event_type
FROM item_event_perf
WHERE item_id = 5
ORDER BY occurred_at DESC;

EXPLAIN
SELECT
    event_id,
    occurred_at,
    event_type
FROM item_event_perf
WHERE item_id = 5
ORDER BY occurred_at DESC;

EXPLAIN ANALYZE
SELECT
    event_id,
    item_id,
    drawer_id,
    occurred_at
FROM item_event_perf
WHERE event_type = 'removed'
  AND occurred_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
ORDER BY occurred_at DESC
LIMIT 100;

EXPLAIN
SELECT
    event_id,
    item_id,
    drawer_id,
    occurred_at
FROM item_event_perf
WHERE event_type = 'removed'
  AND occurred_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
ORDER BY occurred_at DESC
LIMIT 100;


ALTER TABLE item_event_perf
    ADD INDEX idx_perf_item_time (
        item_id,
        occurred_at
    ),
    ADD INDEX idx_perf_type_time (
        event_type,
        occurred_at
    );
SHOW INDEX FROM item_event_perf;

EXPLAIN ANALYZE
SELECT
    event_id,
    occurred_at,
    event_type
FROM item_event_perf
WHERE item_id = 5
ORDER BY occurred_at DESC;

EXPLAIN
SELECT
    event_id,
    occurred_at,
    event_type
FROM item_event_perf
WHERE item_id = 5
ORDER BY occurred_at DESC;

EXPLAIN ANALYZE
SELECT
    event_id,
    item_id,
    drawer_id,
    occurred_at
FROM item_event_perf
WHERE event_type = 'removed'
  AND occurred_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
ORDER BY occurred_at DESC
LIMIT 100;

EXPLAIN
SELECT
    event_id,
    item_id,
    drawer_id,
    occurred_at
FROM item_event_perf
WHERE event_type = 'removed'
  AND occurred_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
ORDER BY occurred_at DESC
LIMIT 100;
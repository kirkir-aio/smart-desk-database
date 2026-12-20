USE smart_desk_db;

-- Q1. SELECT, LIKE and ORDER BY
-- Find all pens and sort them by known weight
SELECT
    item_id,
    item_name,
    item_weight_g
FROM item
WHERE item_name LIKE '%Pen%'
ORDER BY item_weight_g DESC, item_id;

-- Q2. NULL tests
-- Find items with missing RFID or missing weight information
SELECT
    item_id,
    item_name,
    rfid_tag,
    item_weight_g
FROM item
WHERE rfid_tag IS NULL
   OR item_weight_g IS NULL
ORDER BY item_id;

-- Q3. DISTINCT
-- Show the different categories currently present in drawers
SELECT DISTINCT
    c.category_name
FROM current_item_state AS s
INNER JOIN item AS i
    ON s.item_id = i.item_id
INNER JOIN category AS c
    ON i.category_id = c.category_id
WHERE s.drawer_id IS NOT NULL
ORDER BY c.category_name;

-- Q4. INNER JOIN across four tables
-- Show the complete contents of drawer 2
SELECT
    d.drawer_name,
    i.item_name,
    c.category_name,
    i.rfid_tag,
    s.updated_at
FROM current_item_state AS s
INNER JOIN item AS i
    ON s.item_id = i.item_id
INNER JOIN category AS c
    ON i.category_id = c.category_id
INNER JOIN drawer AS d
    ON s.drawer_id = d.drawer_id
WHERE d.drawer_id = 2
ORDER BY i.item_name;

-- Q5. LEFT JOIN and unmatched records
-- Find items without records in the ACTIVE event journal
-- Stapler may appear here because its old event was archived
SELECT
    i.item_id,
    i.item_name
FROM item AS i
LEFT JOIN item_event AS e
    ON i.item_id = e.item_id
WHERE e.event_id IS NULL
ORDER BY i.item_id;

-- Q6. Aggregate functions and NULL handling
SELECT
    COUNT(*) AS total_items,
    COUNT(item_weight_g) AS known_weight_count,
    AVG(item_weight_g) AS average_known_weight,
    MIN(item_weight_g) AS minimum_known_weight,
    MAX(item_weight_g) AS maximum_known_weight
FROM item;

-- Q7. GROUP BY, LEFT JOIN and HAVING
-- Show drawers with at least one active event
SELECT
    d.drawer_id,
    d.drawer_name,
    COUNT(e.event_id) AS active_event_count
FROM drawer AS d
LEFT JOIN item_event AS e
    ON d.drawer_id = e.drawer_id
GROUP BY
    d.drawer_id,
    d.drawer_name
HAVING COUNT(e.event_id) >= 1
ORDER BY active_event_count DESC, d.drawer_id;

-- Q8A. UNION removes duplicate item IDs
-- Items currently in drawer 2 OR belonging to the Pens category
SELECT item_id
FROM current_item_state
WHERE drawer_id = 2
UNION
SELECT item_id
FROM item
WHERE category_id = 2
ORDER BY item_id;

-- Q8B. UNION ALL preserves repeated item IDs
SELECT item_id
FROM current_item_state
WHERE drawer_id = 2
UNION ALL
SELECT item_id
FROM item
WHERE category_id = 2
ORDER BY item_id;


-- Q9. INTERSECT
-- Items currently inside a drawer AND having a known weight
SELECT item_id
FROM current_item_state
WHERE drawer_id IS NOT NULL
INTERSECT
SELECT item_id
FROM item
WHERE item_weight_g IS NOT NULL
ORDER BY item_id;

-- Q10. EXCEPT
-- All items except those currently inside drawers
-- Result: items currently outside the desk
SELECT item_id
FROM item
EXCEPT
SELECT item_id
FROM current_item_state
WHERE drawer_id IS NOT NULL
ORDER BY item_id;

-- Q11. IN with a subquery
-- Items that appear in the active event journal
SELECT
    item_id,
    item_name
FROM item
WHERE item_id IN (
    SELECT item_id
    FROM item_event
)
ORDER BY item_id;

-- Q12. NOT IN with subqueries
-- Items without records in either the active journal or the archive
SELECT
    item_id,
    item_name
FROM item
WHERE item_id NOT IN (
    SELECT item_id
    FROM item_event
)
  AND item_id NOT IN (
    SELECT item_id
    FROM item_event_archive
)
ORDER BY item_id;

-- Q13A. SOME
-- Items heavier than at least one pen with a known weight
SELECT
    item_id,
    item_name,
    item_weight_g
FROM item
WHERE item_weight_g > SOME (
    SELECT item_weight_g
    FROM item
    WHERE category_id = 2
      AND item_weight_g IS NOT NULL
)
ORDER BY item_weight_g DESC, item_id;

-- Q13B. ALL
-- Items heavier than every pen with a known weight
SELECT
    item_id,
    item_name,
    item_weight_g
FROM item
WHERE item_weight_g > ALL (
    SELECT item_weight_g
    FROM item
    WHERE category_id = 2
      AND item_weight_g IS NOT NULL
)
ORDER BY item_weight_g DESC, item_id;

-- Q14. Derived table
-- Find the highest event count among all drawers
SELECT MAX(stats.event_count) AS highest_drawer_event_count
FROM (
    SELECT
        drawer_id,
        COUNT(*) AS event_count
    FROM item_event
    GROUP BY drawer_id
) AS stats;

-- Q15. Common table expressions
-- Find the drawer or drawers with the highest active event count
WITH drawer_activity AS (
    SELECT
        d.drawer_id,
        d.drawer_name,
        COUNT(e.event_id) AS event_count
    FROM drawer AS d
    LEFT JOIN item_event AS e
        ON d.drawer_id = e.drawer_id
    GROUP BY
        d.drawer_id,
        d.drawer_name
),
max_activity AS (
    SELECT MAX(event_count) AS max_event_count
    FROM drawer_activity
)
SELECT
    a.drawer_id,
    a.drawer_name,
    a.event_count
FROM drawer_activity AS a
INNER JOIN max_activity AS m
    ON a.event_count = m.max_event_count
ORDER BY a.drawer_id;


-- Q16. Window function LEAD
-- Calculate completed storage intervals from placed to removed
WITH ordered_events AS (
    SELECT
        item_id,
        event_id,
        event_type,
        occurred_at,
        LEAD(occurred_at) OVER (
            PARTITION BY item_id
            ORDER BY occurred_at, event_id
        ) AS next_event_at,
        LEAD(event_type) OVER (
            PARTITION BY item_id
            ORDER BY occurred_at, event_id
        ) AS next_event_type
    FROM item_event
)
SELECT
    i.item_name,
    o.event_id AS placed_event_id,
    o.occurred_at AS placed_at,
    o.next_event_at AS removed_at,
    TIMESTAMPDIFF(
        SECOND,
        o.occurred_at,
        o.next_event_at
    ) AS storage_seconds
FROM ordered_events AS o
INNER JOIN item AS i
    ON o.item_id = i.item_id
WHERE o.event_type = 'placed'
  AND o.next_event_type = 'removed'
ORDER BY o.event_id;
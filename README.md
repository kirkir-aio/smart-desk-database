# Smart Desk Database

An event-based MySQL database for tracking items stored in the drawers of a smart desk. External sensors are treated as data sources; hardware, frontend, and backend development are outside the project scope.

## Repository

https://github.com/kirkir-aio/smart-desk-database

## Technologies

- MySQL 8.0.31 or later
- InnoDB
- MySQL Workbench
- SQL stored procedures, triggers, views, cursors, and scheduled events

## Main Features

- Item and category management
- Drawer inventory and weight tracking
- Append-only placement and removal events
- Automatically maintained current item locations
- Item weight estimation from sensor weight differences
- Transactional item movement between drawers
- Archived event history with a six-month retention policy
- Integrity constraints and reusable SQL queries
- Query performance analysis using EXPLAIN and EXPLAIN ANALYZE

## Database Design

The core schema contains six tables:

| Table | Purpose |
|---|---|
| `category` | Item categories and optional parent categories |
| `drawer` | Drawer properties and current content weight |
| `item` | Items, RFID tags, and derived item weights |
| `item_event` | Active placement and removal history |
| `current_item_state` | Fast projection of each item's current location |
| `item_event_archive` | Archived historical events |

![Smart Desk ER Diagram](smart_desk_erd.png)

## Setup

Tested with MySQL 8.0.44.

First, create the database:

```sql
CREATE DATABASE smart_desk_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
```

Then execute the files in this order:

1. `01_schema.sql` — tables, constraints, and indexes
2. `02_views.sql` — reusable views
3. `03_seed_base.sql` — categories, drawers, items, and initial states
4. `04_trigger.sql` — automatic state and weight updates
5. `05_move_item.sql` — transactional movement procedure
6. `06_other_procedures.sql` — item lookup and cursor-based statistics
7. `07_retention.sql` — archive procedure and daily scheduled event
8. `07a_demo_scenario.sql` — reproducible demonstration events

Run `07a_demo_scenario.sql` only once on a freshly seeded database.

## Demonstration

After the setup:

- Blue Pen is located in `Top Right`.
- Stapler is located in `Bottom Left`.
- House Keys is outside the desk.
- The active event journal contains five events.
- The archive contains one old Stapler event.

Useful checks:

```sql
CALL lookup_item(1);
CALL lookup_item(999);
CALL get_drawer_event_stats(1);

SELECT *
FROM v_current_drawer_contents
ORDER BY drawer_id, item_id;

SELECT *
FROM v_drawer_statistics
ORDER BY drawer_id;
```

## Additional SQL Files

- `08_queries.sql` demonstrates joins, aggregation, set operations, subqueries, CTEs, SOME/ALL, and a window function.
- `09_integrity_tests.sql` contains deliberate constraint violations. Execute its tests individually; errors are expected.
- `10_performance.sql` creates a separate test table with 50,000 synthetic events. It does not modify the main demonstration data.

## Performance Results

Two composite indexes were evaluated:

```sql
ALTER TABLE item_event_perf
    ADD INDEX idx_perf_item_time (item_id, occurred_at),
    ADD INDEX idx_perf_type_time (event_type, occurred_at);
```

| Test | Before indexing | After indexing |
|---|---|---|
| Item history | Full scan and filesort; 44.2–44.6 ms | Index lookup and backward index scan; 2.75–31.3 ms |
| Recent removed events | Sorting before LIMIT; 51.1–51.2 ms | Index range scan; 11.1–11.2 ms |

These are local single-run measurements on MySQL 8.0.44 with 50,000 synthetic rows, not universal performance guarantees. The main improvement is the change from scanning and sorting large row sets to selective index access.

## Scope and Future Work

The current implementation focuses on database design and implementation. Possible extensions include sensor-device tables, offline synchronization, partitioning, user access control, and a monitoring application.

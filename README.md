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

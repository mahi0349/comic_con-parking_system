# 🎪 Comic-Con India — Multi-Zone Event Parking System

## Database Design

A comprehensive database schema for managing the multi-zone parking facility at Comic-Con India, supporting vehicle tracking, spot allocation, reserved categories, session management, ticketing, and payments.

---

## 📐 Entity-Relationship Diagram

Open the visual, interactive ER diagram:

👉 **[er-diagram.html](./er-diagram.html)**

---

## 🗂️ Entities

| # | Entity                    | Purpose                                                      |
|---|---------------------------|--------------------------------------------------------------|
| 1 | `vehicle_categories`      | Types of vehicles — Bike, Car, SUV, Cab, EV                  |
| 2 | `vehicles`                | Individual vehicles identified by license plate               |
| 3 | `parking_spot_categories` | Access types — General, VIP, Staff, Exhibitor, EV Charging…  |
| 4 | `parking_zones`           | Top-level divisions of the parking facility                   |
| 5 | `parking_levels`          | Floors / levels within a zone                                 |
| 6 | `parking_spots`           | Individual parking slots on a level                           |
| 7 | `parking_sessions`        | Entry/exit record for each vehicle visit                      |
| 8 | `parking_tickets`         | Ticket issued at entry, linked to a session                   |
| 9 | `payments`                | Fee settlement for a completed session                        |

---

## 🔗 Relationships

```
vehicle_categories  1 ──── M  vehicles
vehicle_categories  1 ──── M  parking_spots
parking_spot_categories  1 ──── M  parking_spots
parking_zones       1 ──── M  parking_levels
parking_levels      1 ──── M  parking_spots
vehicles            1 ──── M  parking_sessions
parking_spots       1 ──── M  parking_sessions
parking_sessions    1 ──── 1  parking_tickets
parking_sessions    1 ──── 1  payments
```

### Relationship Details

| Relationship                            | Cardinality | Explanation                                                        |
|-----------------------------------------|:-----------:|--------------------------------------------------------------------|
| vehicle_categories → vehicles           |    1 : M    | Each vehicle belongs to one category; a category has many vehicles  |
| vehicle_categories → parking_spots      |    1 : M    | Each spot is sized for one vehicle type                             |
| parking_spot_categories → parking_spots |    1 : M    | Each spot has one access category (General, VIP, etc.)              |
| parking_zones → parking_levels          |    1 : M    | A zone contains multiple levels                                    |
| parking_levels → parking_spots          |    1 : M    | A level contains multiple spots                                    |
| vehicles → parking_sessions             |    1 : M    | One vehicle can visit many times across the event                   |
| parking_spots → parking_sessions        |    1 : M    | One spot is reused across many sessions over time                   |
| parking_sessions → parking_tickets      |    1 : 1    | Each session gets exactly one ticket at entry                       |
| parking_sessions → payments             |    1 : 1    | Each session has one payment record at exit                         |

---

## 📊 Schema Diagram 

![Comic-Con Parking ER Diagram](./er-diagram.png)

> **Note:** Save your exported image from Eraser.io as `er-diagram.png` in this folder to display it above.
---

## ❓ Design Decisions — Q&A

| Question | Answer |
|----------|--------|
| What vehicles entered the parking facility? | Query `vehicles` joined with `parking_sessions` |
| What type of vehicle entered? | `vehicles.vehicle_category_id` → `vehicle_categories` |
| Which parking spot was assigned? | `parking_sessions.parking_spot_id` → `parking_spots` |
| Which zone/level does the spot belong to? | `parking_spots` → `parking_levels` → `parking_zones` |
| Was the spot reserved? | `parking_spots.spot_category_id` → `parking_spot_categories.is_reserved` |
| When did the vehicle enter/exit? | `parking_sessions.entry_time` / `parking_sessions.exit_time` |
| What ticket was issued? | `parking_tickets.parking_session_id` → `parking_sessions` |
| Can one vehicle visit multiple times? | ✅ Yes — one-to-many: `vehicles` → `parking_sessions` |
| Can one spot be reused? | ✅ Yes — one-to-many: `parking_spots` → `parking_sessions` |
| How is availability tracked? | `parking_spots.is_available` flag, toggled on entry/exit |
| How are charges calculated? | `parking_sessions.exit_time − entry_time` → fee in `payments.amount` |
| How is payment recorded? | `payments` table, 1:1 with `parking_sessions` |
| Can special categories be represented? | ✅ Yes — `parking_spot_categories` (VIP, Staff, Cosplayer Props, Exhibitor, EV Charging) |
| Track currently parked vehicles? | `parking_sessions WHERE status = 'ACTIVE'` |

---

## 📁 Files

| File | Description |
|------|-------------|
| `schema.sql` | Full SQL DDL — all tables, constraints, indexes |
| `er-diagram.html` | Interactive visual ER diagram (open in browser) |
| `README.md` | This documentation |

---

## 🧪 Sample Data Categories

### Vehicle Categories
`Bike`, `Car`, `SUV`, `Cab`, `EV`

### Parking Spot Categories
`General`, `Cosplayer Props`, `Exhibitor`, `Creator`, `VIP`, `Staff`, `EV Charging`

### Payment Methods
`CASH`, `CARD`, `UPI`, `WALLET`

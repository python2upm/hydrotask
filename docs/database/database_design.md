# HydroTrack – Database Design

**Course:** SSW3401 Mobile Application Development, Semester 1 2026/2027
**Database engine:** SQLite via the Flutter `sqflite` package (schema version 1)
**Related files:**
- [`ERD.png`](ERD.png) – entity-relationship diagram
- [`data_dictionary.md`](data_dictionary.md) – every table and column
- [`requirements_to_tables.md`](requirements_to_tables.md) – which requirement uses which table
- [`../../db/hydrotrack_schema.sql`](../../db/hydrotrack_schema.sql) – the SQL script
- Technology selection, security and scalability: see `technology_security_scalability.md` (Person A section)

---

## 1. Overview

HydroTrack is an offline-first hydration tracker. All data is stored on the device in a single SQLite database. There is no backend server and no hosting. The design has **10 tables**, and every table belongs to a user.

![ERD](ERD.png)

## 2. Tables at a glance

| # | Table | Purpose | Rows per user |
|---|---|---|---|
| 1 | `users` | Account, preferences and plan (free or plus) | 1 |
| 2 | `goal_settings` | Base daily goal | 1 |
| 3 | `intake_logs` | Every drink logged | many |
| 4 | `daily_records` | One summary row per day (total, that day's goal, goal-met) | many (one per day) |
| 5 | `goal_adjustments` | Smart Goal settings for a day (HydroTrack+) | many (one per day) |
| 6 | `reminders` | Specific reminder times | many |
| 7 | `reminder_settings` | Reminder mode, active hours, alert options | 1 |
| 8 | `streaks` | Current and longest streak | 1 |
| 9 | `badges` | Fixed list of badges (3, 7, 30 days) | shared by all users |
| 10 | `user_badges` | Which badge each user has earned | many |

## 3. Relationships

| Parent | Child | Type | Meaning |
|---|---|---|---|
| `users` | `goal_settings` | 1 : 1 | Each user has one base goal |
| `users` | `reminder_settings` | 1 : 1 | Each user has one set of reminder settings |
| `users` | `streaks` | 1 : 1 | Each user has one streak record |
| `users` | `intake_logs` | 1 : N | A user logs many drinks |
| `users` | `daily_records` | 1 : N | A user has one record per day |
| `users` | `goal_adjustments` | 1 : N | A user can have Smart Goal settings per day |
| `users` | `reminders` | 1 : N | A user can have many reminder times |
| `users` | `user_badges` | 1 : N | A user can earn many badges |
| `badges` | `user_badges` | 1 : N | One badge can be earned by many users |

`users` and `badges` have a many-to-many relationship, resolved by the `user_badges` table.
`intake_logs` and `daily_records` are linked by `user_id` and `date`, so they have no direct foreign key.

All foreign keys to `users` use `ON DELETE CASCADE`: deleting a user removes all of that user's data.

## 4. Design decisions

1. **All volumes are stored in millilitres.** The ml/oz setting (`users.unit`) only changes what the screen shows. Conversion uses 1 oz = 29.5735 ml, and the app rounds before saving.
2. **Derived values are not stored.** Progress percentage, remaining volume, mascot state, weekly insights and the "Goal Reached" state are calculated from `total_ml`, `effective_goal_ml` and `goal_reached_at`. This avoids values getting out of sync.
3. **Each day stores its own final goal.** `daily_records.effective_goal_ml` keeps the goal in effect at the end of that day, so changing the goal later does not rewrite history. Streaks and history use this value.
4. **Smart Goal is stored per day.** `goal_adjustments` has one row per user per date, so adjustments apply to that day only and reset automatically at midnight (FR-7.3).
5. **Midnight rollover is handled when the app opens.** The app finds days that have not been evaluated, fills in `daily_records`, and updates `streaks` and `user_badges`. Nothing needs to run at exactly 00:00.
6. **Editing or deleting a past log** requires recalculating that day's `total_ml`, `goal_reached_at` and `goal_met`, then re-checking the streak. Do this inside one database transaction.
7. **Notification actions use the same tables.** A drink logged from a notification is saved in `intake_logs` with `source = 'notification'`. A goal set from a notification updates `goal_settings`.
8. **Badges are awarded once.** `UNIQUE (user_id, badge_id)` on `user_badges` prevents duplicates, and earned badges are never deleted when a streak breaks.
9. **Rules are enforced in the database as well as in the app** (see constraints in `data_dictionary.md`).

## 5. Conventions for developers

| Topic | Rule |
|---|---|
| Table and column names | `snake_case` |
| Primary keys | integer, auto-increment (for tables with one row per user, `user_id` is the key) |
| Dates | text, `yyyy-MM-dd`, local date |
| Timestamps | text, ISO 8601 |
| Times of day | text, `HH:mm` (24-hour) |
| Booleans | integer, `0` or `1` |
| Volumes | integer, millilitres |
| Foreign keys | Must be enabled for each connection: `PRAGMA foreign_keys = ON` (in `sqflite`, use `onConfigure`) |
| Queries | Always parameterized (`whereArgs`), never string concatenation |
| Schema changes | Increase the database version, write an `onUpgrade` migration, and update the ERD and SQL together |

## 6. Default rows created on registration

When a user is inserted into `users`, a database trigger creates default rows in `goal_settings` (2000 ml), `reminder_settings` (every 2 hours, active 07:00–23:00, check-in on, vibration only on, pause at goal on) and `streaks` (0 and 0).

The `badges` table is pre-filled with three badges (3, 7 and 30 days).

## 7. How to test the schema

1. Install [DB Browser for SQLite](https://sqlitebrowser.org/).
2. Create a new empty database.
3. Open the **Execute SQL** tab and run `db/hydrotrack_schema.sql`.
4. Try inserting valid and invalid rows to check that the constraints work.

## 8. Known limitations and future work

- The HydroTrack+ plan is stored locally and the upgrade is simulated, so a user with a rooted device could change `users.tier`. A production version would verify the plan on a backend server after a real payment.
- Mascot customizations and advanced weekly insights (HydroTrack+) are future enhancements and need no tables yet. They can be added through a schema migration.
- Optional hardening: database encryption (SQLCipher) and a signature on the plan (`users.tier_sig`).

# HydroTrack – Data Dictionary

SQLite, schema version 1. Types: `INTEGER`, `TEXT`.
**PK** = primary key, **FK** = foreign key, **NN** = NOT NULL. Booleans are stored as `0` or `1`.
Dates are `yyyy-MM-dd`, timestamps are ISO 8601, and times of day are `HH:mm`.

---

## 1. `users`
Accounts, preferences and plan.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| id | INTEGER | PK, auto-increment | – | Unique user ID |
| username | TEXT | NN, UNIQUE (case-insensitive) | – | Login name |
| password_hash | TEXT | NN | – | Salted hash of the password (the real password is never stored) |
| salt | TEXT | NN | – | Random salt used for this user's hash |
| display_name | TEXT | optional | NULL | Name shown on the profile; app shows username if empty |
| unit | TEXT | NN, `ml` or `oz` | `ml` | Display unit only; all data is stored in ml |
| theme | TEXT | NN, `system` / `light` / `dark` | `system` | Appearance setting |
| tier | TEXT | NN, `free` or `plus` | `free` | HydroTrack+ status |
| tier_sig | TEXT | optional | NULL | Optional signature of the tier to detect tampering |
| created_at | TEXT | NN | – | Registration time (ISO 8601) |

## 2. `goal_settings`
One row per user.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| user_id | INTEGER | PK, FK → users.id, ON DELETE CASCADE | – | Owner |
| base_goal_ml | INTEGER | NN, 500 to 10,000 | 2000 | Base daily goal in ml |

## 3. `intake_logs`
Every drink logged. Index: `(user_id, date)`.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| id | INTEGER | PK, auto-increment | – | Log ID |
| user_id | INTEGER | NN, FK → users.id, ON DELETE CASCADE | – | Owner |
| date | TEXT | NN | – | Local date of the drink (`yyyy-MM-dd`) |
| volume_ml | INTEGER | NN, greater than 0 | – | Amount in ml |
| logged_at | TEXT | NN | – | Time of the drink (editable by the user) |
| source | TEXT | NN, `quick` / `hold` / `custom` / `notification` | – | How the entry was created |

## 4. `daily_records`
One summary row per user per day. UNIQUE `(user_id, date)`.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| id | INTEGER | PK, auto-increment | – | Record ID |
| user_id | INTEGER | NN, FK → users.id, ON DELETE CASCADE | – | Owner |
| date | TEXT | NN | – | Day (`yyyy-MM-dd`) |
| total_ml | INTEGER | NN, 0 or more | 0 | Total intake for the day |
| effective_goal_ml | INTEGER | NN, 500 to 10,000 | – | The goal in force at the end of that day (base goal plus Smart Goal adjustments, capped at 10,000) |
| goal_reached_at | TEXT | optional | NULL | Time the day's total first reached the goal; used for "best day" |
| goal_met | INTEGER | NN, 0 or 1 | 0 | 1 if the total met the goal; used for streaks |

## 5. `goal_adjustments`
Smart Goal settings for one day (HydroTrack+). UNIQUE `(user_id, date)`.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| id | INTEGER | PK, auto-increment | – | Row ID |
| user_id | INTEGER | NN, FK → users.id, ON DELETE CASCADE | – | Owner |
| date | TEXT | NN | – | Day the adjustment applies to |
| exercise_on | INTEGER | NN, 0 or 1 | 0 | Exercise adjustment on or off |
| exercise_minutes | INTEGER | must be greater than 0 when `exercise_on` = 1 | 0 | Exercise duration (app adds 350 ml per 30 min) |
| hot_weather_on | INTEGER | NN, 0 or 1 | 0 | Hot weather adjustment on or off (app adds 500 ml) |

## 6. `reminders`
Specific reminder times ("Set times" mode). UNIQUE `(user_id, time)`.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| id | INTEGER | PK, auto-increment | – | Reminder ID |
| user_id | INTEGER | NN, FK → users.id, ON DELETE CASCADE | – | Owner |
| time | TEXT | NN, format `HH:mm` | – | Time of day |
| enabled | INTEGER | NN, 0 or 1 | 1 | Reminder switched on or off |

## 7. `reminder_settings`
One row per user.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| user_id | INTEGER | PK, FK → users.id, ON DELETE CASCADE | – | Owner |
| mode | TEXT | NN, `every` or `times` | `every` | Repeat every few hours, or at set times |
| interval_hours | INTEGER | NN, 1 to 4 | 2 | Hours between reminders in `every` mode |
| active_start | TEXT | NN, format `HH:mm` | `07:00` | Start of active hours |
| active_end | TEXT | NN, format `HH:mm`, must differ from `active_start` | `23:00` | End of active hours (can cross midnight); time outside is Quiet Hours |
| morning_checkin | INTEGER | NN, 0 or 1 | 1 | Daily goal check-in notification |
| vibration_only | INTEGER | NN, 0 or 1 | 1 | Reminders never play a sound |
| pause_at_goal | INTEGER | NN, 0 or 1 | 1 | Stop reminders once today's goal is reached |

## 8. `streaks`
One row per user. Cached counters, recalculated at rollover or after a past log is edited.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| user_id | INTEGER | PK, FK → users.id, ON DELETE CASCADE | – | Owner |
| current_streak | INTEGER | NN, 0 or more | 0 | Consecutive days the goal was met |
| longest_streak | INTEGER | NN, 0 or more | 0 | Best streak so far |
| last_evaluated_date | TEXT | optional | NULL | Last day that has been checked |

## 9. `badges`
Fixed list, pre-filled when the database is created.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| id | INTEGER | PK, auto-increment | – | Badge ID |
| days | INTEGER | NN, UNIQUE, one of 3 / 7 / 30 | – | Streak length needed |
| name | TEXT | NN | – | Badge name |

Seed data: `(3, '3-Day Streak')`, `(7, '7-Day Streak')`, `(30, '30-Day Streak')`.

## 10. `user_badges`
Badges each user has earned. UNIQUE `(user_id, badge_id)`.

| Column | Type | Constraints | Default | Description |
|---|---|---|---|---|
| id | INTEGER | PK, auto-increment | – | Row ID |
| user_id | INTEGER | NN, FK → users.id, ON DELETE CASCADE | – | Owner |
| badge_id | INTEGER | NN, FK → badges.id, ON DELETE CASCADE | – | Badge earned |
| earned_at | TEXT | NN | – | When it was earned |

---

## Trigger

| Name | When | What it does |
|---|---|---|
| `trg_user_defaults` | After a row is inserted into `users` | Creates default rows in `goal_settings`, `reminder_settings` and `streaks` for the new user |

## Indexes

| Index | Table | Columns |
|---|---|---|
| `idx_intake_user_date` | `intake_logs` | `(user_id, date)` |
| (unique) | `daily_records` | `(user_id, date)` |
| (unique) | `goal_adjustments` | `(user_id, date)` |
| (unique) | `reminders` | `(user_id, time)` |
| (unique) | `user_badges` | `(user_id, badge_id)` |

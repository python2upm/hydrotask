# HydroTrack – Requirements to Database Mapping

This table links each functional requirement (from the Week 9 deliverables) to the data it needs and the database tables that support it.
**Derived** means the value is calculated when needed and is not stored.

## Core features

| Feature | FR ID | Requirement (short) | Data needed | Table(s) / column(s) | Stored or derived |
|---|---|---|---|---|---|
| 1. Set Hydration Goal | FR-1.1 | Enter a numeric daily goal (500–10,000 ml) | base goal in ml | `goal_settings.base_goal_ml` | Stored |
| | FR-1.2 | Choose ml or oz, update goal any time | unit preference; goal | `users.unit`, `goal_settings` | Stored (conversion is done in the app) |
| | FR-1.3 | Set goal from a notification reply | goal value, saved unit | `goal_settings`, `users.unit` | Stored |
| 2. Log & Edit Intake | FR-2.1 | Create a log (quick-add or hold the bottle) | volume, time, source, date | `intake_logs` (`source` = `quick` / `hold` / `custom`) | Stored |
| | FR-2.2 | Read today's logs with timestamps | logs for today | `intake_logs` (filter by `user_id` and `date`) | Stored |
| | FR-2.3 | Edit or delete an entry | volume, time | `intake_logs` (update / delete), then update `daily_records` | Stored |
| | FR-2.4 | Log from a notification | volume, source | `intake_logs` (`source` = `notification`) | Stored |
| 3. Display Daily Progress | FR-3.1 | Show percentage and consumed vs target | today's total, today's goal | `daily_records.total_ml`, `effective_goal_ml` | Percentage is derived |
| | FR-3.2 | Show remaining volume; "Goal Reached" state | goal − total | `daily_records` | Derived |
| 4. Schedule Reminders | FR-4.1 | Create, toggle, edit, delete reminders | times, on/off, mode, interval | `reminders`, `reminder_settings.mode`, `interval_hours` | Stored |
| | FR-4.2 | Fire reminders when app is closed; suppress at 100% | pause setting, today's progress | `reminder_settings.pause_at_goal`, `daily_records` | Stored + derived |
| | FR-4.3 | Notification actions with inline reply | handled by the notification plugin; results go to the log/goal tables | `intake_logs`, `goal_settings` | – |
| 5. Display Intake History | FR-5.1 | Keep daily totals across days, midnight rollover | date, total, that day's goal | `daily_records` (one row per user per day) | Stored |
| | FR-5.2 | Chronological history vs. each day's goal | totals and goals by date | `daily_records` | Stored |

## Business / supporting features

| Feature | FR ID | Requirement (short) | Data needed | Table(s) / column(s) | Stored or derived |
|---|---|---|---|---|---|
| 6. Streaks, Badges & Weekly Insights | FR-6.1 | Streak +1 if the day met its goal, else reset to 0; show current and longest | goal-met flag per day, streak counters | `daily_records.goal_met`, `streaks` | Stored (cached counters) |
| | FR-6.2 | Badges at 3, 7 and 30 days, each awarded once | badge list, earned badges | `badges`, `user_badges` (UNIQUE user + badge) | Stored |
| | FR-6.3 | Weekly summary: average, days met (X/7), best day (earliest goal reached) | totals, goals, time the goal was reached | `daily_records.total_ml`, `effective_goal_ml`, `goal_reached_at` | Derived |
| 7. Smart Hydration Goal (HydroTrack+) | FR-7.1 | Free users see it locked; upgrade unlocks it | plan | `users.tier` (`free` / `plus`) | Stored |
| | FR-7.2 | Add exercise and hot-weather adjustments to the base goal (max 10,000 ml) | exercise on + minutes, hot weather on | `goal_adjustments` (+350 ml per 30 min and +500 ml are rules in the app code) | Stored; effective goal is derived |
| | FR-7.3 | Adjustments apply to today only; progress updates at once | date of the adjustment; final goal per day | `goal_adjustments.date`, `daily_records.effective_goal_ml` | Stored |
| 8. Mascot Reminders & Quiet Hours | FR-8.1 | Mascot state from progress (Thirsty / Okay / Almost There / Happy) | today's percentage | `daily_records` | Derived (not stored) |
| | FR-8.2 | Active hours; quiet hours outside them; start ≠ end | start time, end time | `reminder_settings.active_start`, `active_end` (CHECK start ≠ end) | Stored |
| | FR-8.3 | Vibration-only alerts | on/off flag | `reminder_settings.vibration_only` | Stored |

## Other project requirements

| Requirement | Data needed | Table(s) / column(s) |
|---|---|---|
| Local registration, login, logout | username, salted password hash | `users.username`, `password_hash`, `salt` |
| Preferences (units, theme) | unit, theme | `users.unit`, `users.theme` |
| CRUD demonstrated | create / read / update / delete | `intake_logs`, `reminders`, `goal_settings` |
| No unnecessary personal data | only username (display name optional) | `users` |
| Data presentation (chart, progress) | totals and goals over time | `daily_records` |

## Coverage check

| Table | Used by |
|---|---|
| `users` | Login, unit, theme, plan (FR-1.2, 7.1) |
| `goal_settings` | FR-1.1 to 1.3 |
| `intake_logs` | FR-2.1 to 2.4, 4.3 |
| `daily_records` | FR-3, 5, 6.1, 6.3, 7.3, 8.1 |
| `goal_adjustments` | FR-7.2, 7.3 |
| `reminders` | FR-4.1 |
| `reminder_settings` | FR-4.1, 4.2, 8.2, 8.3 |
| `streaks` | FR-6.1 |
| `badges`, `user_badges` | FR-6.2 |

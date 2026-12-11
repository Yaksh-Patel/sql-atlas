# Product analytics: house style

**Fieldnote**, a note-taking app with web and mobile clients. Its tables are a product event
stream plus a users table. A problem declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `users` | one row per account | `user_id int PK`, `signed_up_at timestamp`, `country text`, `plan text` |
| `events` | one row per tracked event | `event_id bigint PK`, `user_id int`, `event_type text`, `platform text`, `occurred_at timestamp`, `properties jsonb` (optional) |
| `sessions` | one row per app session | `session_id bigint PK`, `user_id int`, `started_at timestamp`, `ended_at timestamp` |
| `daily_actives` | one row per UTC date (a nightly rollup) | `stat_date date PK`, `active_users int` |
| `feature_uses` | one row per use of a feature by a user | `use_id bigint PK`, `user_id int`, `feature text`, `used_at timestamp` |

## Conventions

- `users.plan`: `free`, `plus`, `team`. `users.country`: ISO 3166-1 alpha-2 codes (`IN`, `GB`,
  `US`, `DE`, `BR`, …).
- `events.event_type` (lower snake case): `app_open`, `note_create`, `note_edit`, `note_share`,
  `search`, `upgrade_view`, `upgrade_purchase`.
- `events.platform`: `web`, `ios`, `android`.
- Timestamps are `timestamp` (no time zone) in UTC; "a day" means a UTC calendar date
  (`occurred_at::date`).
- Users from 1; event ids from 1, in no particular order relative to time.
- `events.properties` (`jsonb`, only in problems that need it): event-specific details as sent by
  the client SDK, a handful of keys in **camelCase** (`latencyMs`, `resultCount`, `coldStart`,
  `source`, `words`). Several app versions report at once, so a key can be missing, JSON `null`, or
  a number sent as a string; each problem says how to treat them. `search` events carry `source`
  (`toolbar`, `command_bar`, `quick_open`), `latencyMs` and `resultCount`; `app_open` carries
  `coldStart` and `latencyMs`. Other event types can carry a `source` key too, so pick `search`
  events by `event_type`, never by the keys present.
- `daily_actives` (rollup, only in problems that need it): `active_users` is the number of distinct
  users active that UTC date, in the low thousands (about 2,000 to 8,000). The rollup for a date
  runs after the date ends, so today's row, or a date whose rollup failed, has `active_users` NULL
  (not 0).
- `feature_uses.feature` (lower snake case): `templates`, `backlinks`, `voice_memo`, `web_clipper`,
  `handwriting`, `ai_summary`, `kanban_view`, `offline_sync`, `tables`, `ocr_search`, `daily_note`,
  `quick_capture`, `graph_view`, `reminders`, `pdf_annotate`, `link_preview`, `focus_mode`,
  `shared_spaces`, `version_history`, `calendar_sync`. There is no features table; a feature
  "exists" in a problem through its uses. One user can use a feature many times a day.

## Added 2026-12-10

| Table | Grain | Key columns |
|---|---|---|
| `page_loads` | one row per time the web app was opened | `load_id bigint PK`, `user_id int`, `release text`, `loaded_at timestamp`, `load_ms int` |

- `release` is the web app version served, as text such as `5.4.1` or `5.6.0-rc` (text order is
  not release order: `'5.10.0' < '5.9.0'`). Load ids from 1.
- `load_ms` is the time until the page was usable, whole milliseconds, typically 300 to 3,000 with
  a long tail. The browser gives up at 20 seconds and records `load_ms` NULL (a timeout).

## Experiments (added 2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `experiment_exposures` | one row per time a user was shown an A/B test | `exposure_id bigint PK`, `user_id int`, `experiment text`, `variant text`, `exposed_at timestamp` |

- `experiment` and `variant` are lower snake case (`upgrade_page_annual` with `control` and
  `annual_first`; `search_bar_redesign` with `control` and `command_bar`). Every experiment has a
  `control` variant. Exposure ids from 1; they don't follow `exposed_at` (logs arrive late).
- A user is logged again every time they see the tested screen, so one user and variant can have
  many rows. The user's assignment time is their first exposure. A web-client bug put a few users
  in both variants of one experiment; analyses leave those users out.
- A purchase of a paid plan is an `events` row with `event_type = 'upgrade_purchase'`; a user can
  buy more than once (Plus, later Team).

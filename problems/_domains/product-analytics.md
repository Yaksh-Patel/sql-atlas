# Product analytics: house style

**Fieldnote**, a note-taking app with web and mobile clients. Its tables are a product event
stream plus a users table. A problem declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `users` | one row per account | `user_id int PK`, `signed_up_at timestamp`, `country text`, `plan text` |
| `events` | one row per tracked event | `event_id bigint PK`, `user_id int`, `event_type text`, `platform text`, `occurred_at timestamp` |
| `sessions` | one row per app session | `session_id bigint PK`, `user_id int`, `started_at timestamp`, `ended_at timestamp` |

## Conventions

- `users.plan`: `free`, `plus`, `team`. `users.country`: ISO 3166-1 alpha-2 codes (`IN`, `GB`,
  `US`, `DE`, `BR`, …).
- `events.event_type` (lower snake case): `app_open`, `note_create`, `note_edit`, `note_share`,
  `search`, `upgrade_view`, `upgrade_purchase`.
- `events.platform`: `web`, `ios`, `android`.
- Timestamps are `timestamp` (no time zone) in UTC; "a day" means a UTC calendar date
  (`occurred_at::date`).
- Users from 1; event ids from 1, in no particular order relative to time.

# Product analytics: house style

**Fieldnote**, a note-taking app with web and mobile clients. Its tables are a product event
stream plus a users table. A problem declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `users` | one row per account | `user_id int PK`, `signed_up_at timestamp`, `country text`, `plan text` |
| `events` | one row per tracked event | `event_id bigint PK`, `user_id int`, `event_type text`, `platform text`, `occurred_at timestamp`, `properties jsonb` (optional) |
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
- `events.properties` (`jsonb`, only in problems that need it): event-specific details as sent by
  the client SDK, a handful of keys in **camelCase** (`latencyMs`, `resultCount`, `coldStart`,
  `source`, `words`). Several app versions report at once, so a key can be missing, JSON `null`, or
  a number sent as a string; each problem says how to treat them. `search` events carry `source`
  (`toolbar`, `command_bar`, `quick_open`), `latencyMs` and `resultCount`; `app_open` carries
  `coldStart` and `latencyMs`.

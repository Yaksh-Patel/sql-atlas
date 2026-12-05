# Streaming: house style

**Halcyon Reel**, a subscription video service with a catalogue of films and documentaries,
watched on TVs, phones, tablets and the web. Every streaming problem uses these tables and
conventions; a problem declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `viewers` | one row per account | `viewer_id int PK`, `display_name text`, `country text`, `plan text`, `joined_at timestamp` |
| `titles` | one row per catalogue title | `title_id int PK`, `name text`, `genre text`, `release_year int`, `runtime_minutes int` |
| `plays` | one row per playback started | `play_id bigint PK`, `viewer_id int`, `title_id int`, `device text`, `started_at timestamp`, `seconds_watched int` |
| `ratings` | one row per viewer per rated title | `viewer_id int`, `title_id int`, `stars int`, `rated_at timestamp` |

## Conventions

- Ids are positive integers: viewers from 1, titles from 500, plays from 1 (play ids are not in
  time order).
- `titles.genre` (lower snake case, one per title): `drama`, `comedy`, `thriller`,
  `documentary`, `animation`, `sci_fi`.
- `titles.release_year` is a four-digit year between 1980 and 2025. `titles.runtime_minutes` is
  between 20 and 200, or NULL when the runtime has not been recorded yet.
- Title names are invented and need not be unique (a remake can share its original's name), so
  always identify a title by `title_id`.
- One viewer can play the same title many times: rewatching, or stopping and resuming, starts a
  new play.
- `viewers.plan`: `basic`, `standard`, `premium`. `viewers.country`: ISO 3166-1 alpha-2 codes.
- `plays.device`: `tv`, `mobile`, `tablet`, `web`. `ratings.stars` is 1 to 5.
- `plays.seconds_watched` is how long the playback ran, from 0 up to a few hours, or NULL when
  the app never reported it (it crashed or lost its connection). `plays.device` is never NULL.
- Timestamps are `timestamp` (no time zone), read as UTC, between 2023 and 2025.

# Gaming: house style

**Gravelpine Games**, a small invented studio running one online arcade game: a solo
score-attack mode with seasonal leaderboards, and four-player arena matches. Its tables are
players, seasons, score-attack runs, matches and in-game purchases. Every gaming problem uses
these tables and conventions; a problem declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `players` | one row per player account | `player_id int PK`, `handle text`, `region text`, `joined_at timestamp` |
| `seasons` | one row per season | `season_id int PK`, `name text`, `starts_at timestamp`, `ends_at timestamp` |
| `scores` | one row per finished score-attack run (an attempt) | `attempt_id bigint PK`, `player_id int`, `season_id int`, `points int`, `finished_at timestamp` |
| `matches` | one row per arena match | `match_id bigint PK`, `mode text`, `started_at timestamp`, `ended_at timestamp` |
| `match_players` | one row per player per match | `match_id bigint`, `player_id int`, `result text`, `xp_earned int` |
| `purchases` | one row per in-game purchase | `purchase_id int PK`, `player_id int`, `item_type text`, `price numeric(8,2)`, `purchased_at timestamp` |

## Conventions

- Ids are positive integers: players from 3001, matches from 800001, purchases from 9001,
  attempts from 1 (attempt ids are not in time order).
- `season_id` is the year's last two digits followed by the season number: `2501` is the first
  season of 2025, `2503` the third. Seasons are quarterly and never overlap.
- A season runs from `starts_at` (inclusive) to `ends_at` (exclusive); each season's `ends_at`
  is the next season's `starts_at` (`2502` runs from `2025-04-01 00:00` to `2025-07-01 00:00`).
  Matches have no season column: a match belongs to the season in which it started.
- A player can have many attempts in a season, and any number of attempts with the same points.
  Abandoned runs are not logged, so `scores.points` is never NULL; it ranges from 0 to 250,000,
  higher is better.
- `players.handle` is unique but can change, so always key on `player_id`. `players.region`:
  `eu`, `na`, `latam`, `apac` (lower case).
- `matches.mode`: `ranked`, `casual`, `custom`. `match_players.result`: `win`, `loss`, `draw`,
  `left_early` (lower snake case). `ended_at` is NULL while a match is still being played.
- A match has at most one `win`. In a drawn match nobody wins: the players still in it get
  `draw`. `left_early` can appear in any match, won or drawn.
- `purchases.item_type`: `skin`, `emote`, `season_pass`, `booster`. Money is `numeric(8,2)` in
  one currency, from 0.99 to 49.99.
- Timestamps are `timestamp` (no time zone), read as UTC, between 2023 and 2025.
- Handles and names are invented; no real players, games or studios.

## Added tables and columns (2026-12-06)

| Table | Grain | Key columns |
|---|---|---|
| `maps` | one row per arena map, current or retired | `map_id int PK`, `name text`, `in_rotation boolean` |
| `matches` (extra column) | | `map_id int` (NULL for custom lobbies on levels built by players) |
| `sessions` | one row per time a player opens the game | `session_id bigint PK`, `player_id int`, `started_at timestamp`, `ended_at timestamp` |

- `map_id` is a small integer from 1. Maps with `in_rotation = false` are retired: they can't be
  queued any more, but old matches on them stay in `matches`. There is always at least one map
  in rotation. Any mode can be played on any map; a NULL `map_id` only occurs in `custom` mode.
- Session ids start at 50001 and are not in time order. A session can run past midnight; its
  play day is the date of `started_at`. A player can have several sessions on one day.

## Added tables and columns (2026-12-09)

| Table | Grain | Key columns |
|---|---|---|
| `guild_members` | one row per player in a guild | `player_id int PK`, `guild_id int`, `season_xp int`, `joined_at timestamp` |
| `sessions` (extra column) | | `platform text`; `player_id` may be NULL |
| `match_log` | one row per line of an arena match's server log | `match_id bigint`, `line_no int`, `line text`; PK (`match_id`, `line_no`) |

- A player belongs to at most one guild; guild ids are small integers from 1. `season_xp` is
  tallied nightly: NULL means not tallied yet (joined since the last tally), `0` means tallied
  with nothing earned.
- `sessions.platform`: `pc`, `console`, `mobile` (lower case). Guest sessions, played without
  signing in, have a NULL `player_id`.
- Every complete `match_log.line` starts with the match clock `[mm:ss]` and a space. Kill lines
  read `<killer> eliminated <victim>[ with <weapon>][ (assist: <handle>)]`; other lines are
  system messages, chat (`<handle>: <message>`) or lines the logger cut off. A cut-off line can
  stop anywhere, even inside the clock (`[04:3`). Handles in the log are
  case-insensitive (written as typed in the lobby); a player eliminating themselves is a fall.

## Added tables and columns (2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `tournament_entries` | one row per player who entered a ladder cup | `tournament_id int`, `player_id int`, `seed int`, `withdrawn_at timestamp`; PK (`tournament_id`, `player_id`), unique (`tournament_id`, `seed`) |

- Ladder cups are small weekend knockout tournaments for arena players. Tournament ids start at
  101 and are not in date order.
- `seed` is fixed when entries close: 1 is the best, and seeds are unique within a cup. A player
  who pulls out keeps their row with the time in `withdrawn_at` (NULL while still in the cup), and
  seeds are not renumbered, so the remaining seeds can have gaps.

## Added conventions (2026-12-10, retention)

- When a guest makes an account, the game links that device's earlier guest sessions to the new
  `player_id`, so a player can have `sessions` that started before their `joined_at`. A player
  can also have an account and no sessions at all.

## Added tables (2026-12-10, batch 10h)

| Table | Grain | Key columns |
|---|---|---|
| `season_ratings` | one row per player per season they played ranked arena in | `season_id int`, `player_id int`, `rating int`; PK (`season_id`, `player_id`) |
| `device_logins` | one row per account per device it has signed in on | `player_id int`, `device_id text`, `first_login_at timestamp`; PK (`player_id`, `device_id`) |

- `rating` is the player's ranked rating when the season closed, a whole number from 0 to 3,000,
  higher is better. Equal ratings are common. A player with no ranked match in a season has no
  row for it.
- `device_id` is an opaque identifier the client makes on first launch: `dv-` and six lower-case
  hex digits (`dv-3fa91c`). Several accounts can sign in on one device (a shared family console,
  or one person's second account), and one account can use several devices.

## Added values (2026-12-22)

- `matches.mode` (more values): the arena also runs limited-time modes beside the usual three:
  `duos`, `gem_rush`, `blackout`. Limited-time modes are only used in problems that need more than
  three modes; they work like any other mode (up to four players, at most one `win`).
- `match_players.result` is NULL while the match is still being played (`matches.ended_at` is NULL).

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
| `plans` | one row per subscription plan | `plan text PK`, `screen_limit int` |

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
- `viewers.plan`: `basic`, `standard`, `premium`, and a `duo` tier (2 screens) in problems that
  need a fourth plan. `viewers.country`: ISO 3166-1 alpha-2 codes.
- `plays.device`: `tv`, `mobile`, `tablet`, `web`. `ratings.stars` is 1 to 5.
- `plays.seconds_watched` is how long the playback ran, from 0 up to a few hours, or NULL when
  the app never reported it (it crashed or lost its connection). `plays.device` is never NULL.
- Timestamps are `timestamp` (no time zone), read as UTC, between 2023 and 2025.
- A viewer is an **account**, which a household may share across several screens. `plans` gives
  each plan's `screen_limit`, the most plays an account may have running at once: `basic` 1,
  `standard` 2, `premium` 4, `duo` 2. Two plans can share a screen limit (`duo` and `standard`),
  so a screen limit doesn't identify a plan. An account is judged by its current `viewers.plan`.
- A play with a known duration runs over the half-open interval
  `[started_at, started_at + seconds_watched seconds)`: it is running at its start instant but no
  longer at its end instant, so a play that ends at the exact moment another starts does not
  overlap it. A play with `seconds_watched` 0 is never running; one with NULL has no known end.

## Subscriptions and payments (added 2026-12-06)

| Table | Grain | Key columns |
|---|---|---|
| `subscriptions` | one row per subscription a viewer started | `subscription_id int PK`, `viewer_id int`, `plan text`, `started_at timestamp` |
| `payments` | one row per charge or refund | `payment_id bigint PK`, `subscription_id int`, `paid_at timestamp`, `amount_pence int` |

- Subscription ids from 100, payment ids from 9000 (not in time order).
- Monthly prices in pence: `basic` 599, `standard` 1099, `premium` 1599. Money is whole pence in
  an `int`, so `SUM` gives an integer and percentages need `100.0`, not `100`.
- A new subscription usually starts with a free trial (0 to 30 days), so the first charge can
  come after `started_at`; renewals then fall on the same day each month (the month's last day
  when it is shorter). A subscription cancelled during its trial has no payments.
- Cancelling and coming back, or changing plan, starts a new `subscriptions` row for the same
  `viewer_id`. Subscription ids don't follow `started_at` (some accounts were migrated from an
  older system), so "latest" means by time, not by id.
- A refund is a `payments` row with a negative `amount_pence`, a few days after the charge it
  reverses. `amount_pence` is never 0.

## Cast and play histograms (added 2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `cast_credits` | one row per performer credited on a title | `title_id int`, `performer text`, `billing_position int`; PK `(title_id, billing_position)`, unique `(title_id, performer)` |
| `watch_time_histogram` | one row per genre per whole minute watched | `genre text`, `minutes_watched int`, `plays int`; PK `(genre, minutes_watched)` |

- `billing_position` is the performer's place in the credits: 1 is top-billed, smaller comes
  first. Positions are unique within a title but can skip numbers (1, 2, 5), and credits are
  loaded in no particular order. A performer is credited at most once per title, and the same
  performer can appear on many titles. A title can have no credits loaded yet.
- `watch_time_histogram` is a nightly roll-up of `plays`: `plays` counts the plays in that genre
  whose watch time, rounded down to a whole minute, is `minutes_watched` (0 to about 240). A
  bucket is created the first time a play of that length is seen and never deleted; removing
  plays later (test accounts, fraud) can leave it at `0`, so `plays >= 0`. Counts are large (one
  bucket can hold tens of thousands).

## Plan changes and comebacks (added 2026-12-10)

No new tables; this pins down how `subscriptions` and `payments` behave when a viewer changes
plan or returns.

- Only a viewer's first subscription has a free trial. A subscription started to change plan or
  to come back after cancelling is charged at once, on its `started_at`.
- An **upgrade** starts the new subscription mid-cycle and charges it the same day; the old
  subscription takes no more charges. So a month can hold two charges for one viewer: the old
  plan's renewal, then the new plan's first charge.
- A **downgrade** starts the new subscription on the old one's next renewal day.
- A viewer has one subscription running at a time, and two charges of one viewer never share a
  `paid_at`.
- A viewer can cancel and come back within the same calendar month.

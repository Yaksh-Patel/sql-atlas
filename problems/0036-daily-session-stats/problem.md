---
id: 36
slug: daily-session-stats
title: Daily sessions, median length and one-event share
difficulty: hard
categories: [lag-lead, window-functions, percentiles]
domain: product-analytics
ordered: true
hints:
  - Put each user's events in time order and compare every event with that user's previous one. A user's first event, or a gap of more than 30 minutes, starts a new session.
  - A running SUM of those "starts a session" flags numbers each user's sessions. Group by user and that number to get one row per session, then group the sessions by the date they started.
  - "SUM(CASE WHEN gap IS NULL OR gap > INTERVAL '30 minutes' THEN 1 ELSE 0 END) OVER (PARTITION BY user_id ORDER BY occurred_at, event_id). For the median, ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes))::numeric, 2)."
added: 2026-12-06
---

Fieldnote doesn't log sessions reliably, so the product team wants them rebuilt from the event
stream, and then a daily summary: how many sessions, how long a typical one lasts, and how many
are a single tap and gone.

**Building sessions.** Take each user's events in time order, across all event types and all
platforms (switching from web to mobile doesn't end a session).

- A user's first event starts a session.
- Each later event joins the session of that user's previous event if it happened **at most 30
  minutes** after it. A gap of exactly 30 minutes (`00:30:00`) stays in the same session; a gap
  of more than 30 minutes, even by one second, starts a new session.
- Gaps are measured only between events of the **same user**. Other users' events don't matter.
- Two events of one user at the same timestamp are in the same session.

A session's **length** is its last event's `occurred_at` minus its first event's, in minutes,
with seconds counting as a fraction (90 seconds is 1.5 minutes). A session with one event has
length 0, and it still counts towards the median. A session belongs to the UTC date of its
**first** event (`occurred_at::date`), even if it runs past midnight.

For each date, report:

- the number of sessions that started on it;
- the **median** session length: the continuous (interpolated) median of those sessions'
  lengths, as `PERCENTILE_CONT(0.5)` computes it (with an even number of sessions, the mean of
  the middle two), rounded to 2 decimal places with `ROUND(…, 2)` as a `numeric`, e.g. `12.50`
  or `0.00`. Round only the final median;
- the percentage of those sessions that have **exactly one event**, `100 × single-event
  sessions / sessions`, rounded to 1 decimal place with `ROUND(…, 1)` as a `numeric`, e.g.
  `33.3`, `100.0` or `0.0`. Count events, not distinct timestamps: two events at the same
  moment make a two-event session.

Every statistic is per **session**: a session with ten events counts once, like a session with
one.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `session_date` | the UTC date the sessions started, as a `date` |
| `sessions` | the number of sessions that started on that date |
| `median_minutes` | the median length of those sessions, in minutes |
| `single_event_pct` | the percentage of those sessions with exactly one event |

Return one row per date on which at least one session started. A date with events but no
session starts (only the tail of a session that began the day before) does not appear. Order
the rows by `session_date` ascending (`ORDER BY session_date`).

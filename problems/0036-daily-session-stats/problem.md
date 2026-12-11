---
id: 36
slug: daily-session-stats
title: Daily sessions, median length and one-event share
difficulty: hard
categories: [lag-lead, window-functions, percentiles]
domain: product-analytics
ordered: true
hints:
  - Put each user's events in time order and compare every event with the same user's previous one. A user's first event, or a gap of more than 30 minutes, starts a new session.
  - A running total of those "starts a session" flags numbers each user's sessions. Group by user and that number to get one row per session (start, length, event count), then group the sessions by the date they started.
  - "`SUM(CASE WHEN gap IS NULL OR gap > INTERVAL '30 minutes' THEN 1 ELSE 0 END) OVER (PARTITION BY user_id ORDER BY occurred_at, event_id)` numbers the sessions; the median is `PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes)`, cast to `numeric` before rounding."
added: 2026-12-06
---

Fieldnote doesn't log sessions reliably, so the product team wants them rebuilt from the event
stream, then summed up per day: how many sessions, how long a typical one lasts, and what share
are a single tap and gone.

**Sessions.** Take each user's own events in time order, across all event types and platforms.
A user's first event starts a session. Each later event joins the session of the same user's
previous event if it came at most 30 minutes after it: a gap of exactly 30 minutes stays in the
session, and a gap of 30 minutes and 1 second starts a new one. Events at the same moment are in
the same session.

A session's **length** is the time from its first event to its last, in minutes, with seconds as
a fraction (90 seconds is 1.5). A one-event session has length 0. A session belongs to the date
of its first event, even if it runs past midnight.

**Per date**, over the sessions that started on it, each counting once however many events it
has:

- the number of sessions;
- the median length: the middle value, or the mean of the middle two when the count is even,
  rounded to 2 decimal places only at the end;
- the percentage of sessions with exactly one event, rounded to 1 decimal place. Two events at
  the same moment make a two-event session.

For example, user 1 has events at 09:00, 09:12, 09:40 and 14:05 on 14 May, and user 2 at 23:50
that night and 00:15 the next morning. That is three sessions starting on 14 May, of 40, 0 and
25 minutes: 3 sessions, a median of 25.00 and 33.3 per cent single-event.

| Column | Meaning |
|---|---|
| `session_date` | the date the sessions started, a date (not a timestamp) |
| `sessions` | the number of sessions that started that day |
| `median_minutes` | their median length in minutes, rounded to 2 decimal places |
| `single_event_pct` | the percentage of them with exactly one event, rounded to 1 decimal place |

One row per date on which at least one session started; a date with only the tail of an earlier
session doesn't appear. Order by `session_date`, earliest first.

---
id: 44
slug: back-after-two-weeks
title: Players back after two weeks away
difficulty: medium
categories: [lag-lead, dates, window-functions]
domain: gaming
ordered: true
hints:
  - Work in play days, not sessions. For each day a player played, you need the player's previous play day, which is what LAG gives, as long as each player is looked at on their own and in time order.
  - Take the gap as one date minus another, which is a whole number of days. Look up the previous day over all of a player's sessions, and only then keep the returns that fall in 2024.
  - LAG(play_day) OVER (PARTITION BY player_id ORDER BY play_day), over one row per player and play day; a return is a row where play_day - previous day >= 14.
added: 2026-12-06
---

Gravelpine Games sends a "welcome back" chest to players who come back to the game after a long
break, and wants the list of every comeback in **2024**.

Every time a player opens the game, one row is added to `sessions`. A session's **play day** is
the date of its `started_at`; a session that runs past midnight belongs to the day it started.
A player can have several sessions on one day. `session_id` values are not in time order.

A player **returns** on a play day when their previous play day (their latest play day before
it) is **14 or more days** earlier. The gap is counted in calendar days, the later date minus
the earlier one, whatever the times of day: a player who played on 1 March and next on 15 March
has a gap of 14 and returns on 15 March; next on 14 March, the gap is 13 and it is not a
return. A player's very first play day is never a return: there is nothing to come back from.

Report the returns whose play day is in 2024 (1 January to 31 December). The previous play day
may be earlier than that: `sessions` also holds 2023 and 2025, and a player last seen in
December 2023 who comes back in January 2024 counts.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `last_played_on` | their previous play day (a `date`) |
| `returned_on` | the play day they came back (a `date`) |
| `days_away` | `returned_on - last_played_on`, in days (an integer) |

Return one row per return (a player can return several times), ordered by `returned_on`, then
`player_id` (`ORDER BY returned_on, player_id`).

---
id: 44
slug: back-after-two-weeks
title: Players back after two weeks away
difficulty: medium
categories: [lag-lead, dates, window-functions]
domain: gaming
ordered: true
hints:
  - Work in play days, not sessions. For each day a player played, you need that player's previous play day, looking at each player on their own and in time order.
  - Subtracting one date from another gives a whole number of days. Look up the previous day over all of a player's play days, and only then keep the returns that fall in 2024.
  - "`LAG(play_day) OVER (PARTITION BY player_id ORDER BY play_day)`, over one row per player and play day; a return is a row where `play_day - last_played_on >= 14`."
added: 2026-12-06
---

Gravelpine Games sends a "welcome back" chest to players who come back to the game after a long
break, and wants the list of every comeback in **2024**.

Each time a player opens the game, a row goes into `sessions`. A session's **play day** is the
date of its `started_at`, even if it runs past midnight. A player can have several sessions on
one day, and `session_id` values are not in time order.

A player **returns** on a play day when their previous play day is 14 or more calendar days
earlier, whatever the times of day. For example, a player who played on 1 March and next on 15
March returns on 15 March, 14 days away; if they had come back on 14 March instead (13 days),
it would not be a return. A player's first play day is never a return.

List the returns whose play day falls in 2024. The previous play day can be earlier: a player
last seen in December 2023 who comes back in January 2024 counts.

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `last_played_on` | their previous play day, a date |
| `returned_on` | the play day they came back, a date |
| `days_away` | the number of calendar days from `last_played_on` to `returned_on`, a whole number |

One row per return (a player can return several times). Order by `returned_on`, earliest first,
then by `player_id`.

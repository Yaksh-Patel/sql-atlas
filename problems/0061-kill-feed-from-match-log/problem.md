---
id: 61
slug: kill-feed-from-match-log
title: Kill feed from raw match-log lines
difficulty: hard
categories: [strings, aggregation, ranking]
domain: gaming
ordered: true
hints:
  - "Parse first, count later. Postgres can return a regular expression's bracketed groups as a text array (NULL when the line doesn't match), so one pattern can both recognise a kill line and pull out the killer, the victim and the assister. Anchor it to the start and the end of the line, so chat lines and cut-off lines can't match part-way."
  - "Once each kill line is a row (match, killer, victim, assister), lower-case the handles straight away and turn every line into up to three credits: a kill for the killer (not on a fall), an assist for the assister, a death for the victim. Stack those credits, keeping duplicates, then add them up per match and player."
  - "One pattern that works: '^\\[\\d\\d:\\d\\d\\] (\\w+) eliminated (\\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \\(assist: (\\w+)\\))?$'. Then RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC)."
added: 2026-12-09
---

Gravelpine Games' arena servers write a plain-text log of every match, one row of `match_log`
per line. The esports team wants a scoreboard for each match, built straight from those logs.

The lines that matter are **kill lines**. A kill line is, as the **whole line**: the match clock
`[mm:ss]` and a space; the killer's handle, ` eliminated `, the victim's handle; then optionally
` with ` and a weapon of one or more lower-case words; then optionally ` (assist: `, the
assister's handle and `)`. When both appear, the weapon comes first:

```text
[04:05] Moss eliminated Kito with throwing axe (assist: Wren_3)
```

Every other line is ignored: system lines (`[00:00] match start`), chat lines
(`[mm:ss] handle: message`, whose message can mention eliminations too), and lines the logger
cut off part-way.

Handles are letters, digits and underscores, and are not case-sensitive: `Vex_7` and `VEX_7`
are one player. A **fall** is a kill line whose killer and victim are the same player: a death
for them and a kill for nobody. A fall never has an assist.

For each match, score every player named in at least one kill line, as killer, victim or
assister:

- `kills`: kill lines with them as the killer, falls excluded;
- `assists`: kill lines with them as the assister;
- `deaths`: kill lines with them as the victim, falls included;
- `position`: by `kills`, most first, then by `assists`, most first. Players equal on both share
  a position, and the next position skips past them (1, 2, 2, 4).

For example, a match whose only kill lines are `[01:00] Ana eliminated Bex (assist: Cyd)`,
`[02:00] bex eliminated cyd` and `[03:00] Cyd eliminated CYD with lava` gives `ana` 1, 0, 0 and
`bex` 1, 0, 1, both in position 1, and `cyd` 0, 1, 2 in position 3.

| Column | Meaning |
|---|---|
| `match_id` | the match |
| `handle` | the player's handle, in lower case |
| `kills` | their kills |
| `assists` | their assists |
| `deaths` | their deaths |
| `position` | their place, starting at 1 in every match |

One row per match and player named in its kill lines; a match with no kill lines has no rows.
Order by `match_id`, then `position`, then `handle`, all ascending.

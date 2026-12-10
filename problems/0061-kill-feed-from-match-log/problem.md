---
id: 61
slug: kill-feed-from-match-log
title: Kill feed from raw match-log lines
difficulty: hard
categories: [strings, aggregation, ranking]
domain: gaming
ordered: true
hints:
  - "Parse first, count later. `regexp_match(line, pattern)` returns the pattern's bracketed groups as a text array (NULL when the line doesn't match), so one pattern can both recognise a kill line and pull out the killer, the victim and the assister. Anchor it with `^` and `$` so chat lines and cut-off lines can't match part-way."
  - "Once each kill line is a row (match, killer, victim, assister), lower-case the handles and turn every line into up to three credits: a kill for the killer (not on a fall), an assist for the assister, a death for the victim. UNION ALL those, then add them up per match and player."
  - "One pattern that works: `'^\\[\\d\\d:\\d\\d\\] (\\w+) eliminated (\\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \\(assist: (\\w+)\\))?$'`. Then `RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC)`."
added: 2026-12-09
---

Gravelpine Games' arena servers write a plain-text log of every match. The esports team wants a
scoreboard for each match, built straight from those logs.

`match_log` has one row per log line: `match_id`, `line_no` (1, 2, 3, … within the match) and
the `line` itself. Every line starts with the match clock, `[mm:ss]`, and a space. The lines
that matter are **kill lines**, which look exactly like one of these:

```text
[03:14] Vex_7 eliminated Moss
[03:20] Vex_7 eliminated Kito with bow
[03:41] Kito eliminated Moss (assist: Vex_7)
[04:05] Moss eliminated Kito with throwing axe (assist: Wren_3)
```

That is: the killer's handle, ` eliminated `, the victim's handle; then, optionally, ` with ` and
a weapon (one or more lower-case words); then, optionally, ` (assist: ` the assister's handle
and `)`. When both appear, the weapon comes first.

- **Handles** are 3 to 16 letters, digits or underscores, never spaces. They are **not
  case-sensitive**: the log writes a handle the way it was typed in the lobby, so `Vex_7`,
  `vex_7` and `VEX_7` are the same player. Report handles in **lower case**.
- A **fall** is a kill line whose killer and victim are the same player
  (`[05:02] Moss eliminated moss with lava`). It is a death for that player and a kill for nobody.
  A fall never has an assist.

Every other line is ignored:

- system lines, such as `[00:00] match start`;
- chat lines, `[mm:ss] handle: message`, where the message is free text and can mention
  eliminations too;
- lines the logger cut off part-way, such as `[06:12] Kito eliminated Vex_7 (assist: Mo`.

A line is a kill line only if the **whole line** has the shape above; a cut-off line never does.

For each match, score every player named in at least one of its kill lines, as killer, victim
or assister:

- `kills`: kill lines with them as the killer, falls excluded;
- `assists`: kill lines with them as the assister;
- `deaths`: kill lines with them as the victim, falls included;
- `position`: their place in the match, by `kills` (most first), then by `assists` (most first).
  Players equal on both share a position and the next position skips past them (1, 2, 2, 4).

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `match_id` | the match |
| `handle` | the player's handle, in lower case |
| `kills` | integer |
| `assists` | integer |
| `deaths` | integer |
| `position` | integer, restarting at 1 in every match |

Return one row per match and player. A player named only in chat or in cut-off lines gets no
row, and a match with no kill lines has no rows. Order the rows by `match_id`, then `position`,
then `handle`, all ascending (`ORDER BY match_id, position, handle`).

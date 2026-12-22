## Approach

One row of the answer is a player on a day, so that is the group. Join `match_players` to `matches`
to get each match's mode and start time, turn the start time into a date, and group by both:

```sql
GROUP BY mp.player_id, m.started_at::date
HAVING COUNT(DISTINCT m.mode) >= 3
```

`COUNT(DISTINCT m.mode)` counts each mode once however many times it was played. The condition is
about a whole group, not a single match, so it goes in `HAVING`; `WHERE` runs before the groups exist.

You can also remove the repeats first, with `SELECT DISTINCT` on player, day and mode, and then count
the rows that are left.

## Common mistakes

- **Counting matches.** `COUNT(*)` and `COUNT(m.mode)` both count every match, so three ranked
  matches look like three modes.
- **Grouping by player alone.** Ranked on Monday, casual on Tuesday and duos on Wednesday then add up
  to three modes, though no day had more than one.
- **Grouping by the raw timestamp.** Every match starts at its own moment, so each group holds one
  match and nobody reaches three.
- **`= 3` or `> 3`.** Three or more includes both exactly three and four.
- **One row per player.** The badge is per day. A player who earns it twice has two rows.
- **The wrong day.** A match that starts at 23:50 and ends after midnight belongs to the day it
  started. A match still going on has no end time at all, but it has a start.
- **Extra filters.** Leaving early or not having a result yet doesn't stop a match from counting.

## In an interview

Say the grain first ("one row per player per day"), because it gives you the `GROUP BY`. Then ask what
"a day" means: whose time zone, and what happens to a match that crosses midnight.

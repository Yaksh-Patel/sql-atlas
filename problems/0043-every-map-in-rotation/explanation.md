## Approach

"Has played every map in the rotation" is **relational division**: keep the players whose set of
maps contains the whole rotation. The simplest way in SQL is to count.

1. Join each player's matches to `maps`, keeping only rotation maps. Retired maps and matches
   with no map drop out here, so they can't help anyone.
2. Group by player. `COUNT(*)` is then their number of rotation matches, repeats included.
3. Keep the player when the number of **different** rotation maps they played equals the number
   of maps in the rotation, counted from the `maps` table:

```sql
HAVING COUNT(DISTINCT m.map_id) = (SELECT COUNT(*) FROM maps WHERE in_rotation)
```

The comparison is about a group, so it goes in `HAVING`; a `WHERE` runs before the rows are
grouped and can't see the count. Because the join only keeps rotation maps, a player can never
have more different maps than the rotation, so `=` and `>=` give the same answer.

The textbook alternative reads like the definition: a player qualifies when there is **no**
rotation map that they have **not** played, two `NOT EXISTS` inside each other. It needs no
counting and is a good check on the counting version (see the alternative solutions).

## Common mistakes

- **`COUNT(*)` instead of `COUNT(DISTINCT map_id)`.** It counts matches, so a player who played
  one map five times looks as if they had covered five maps.
- **A fixed number.** `= 4` matches the example and nothing else; the rotation changes, so the
  target has to come from `maps`.
- **All maps as the target.** `SELECT COUNT(*) FROM maps` includes retired maps, which nobody can
  queue for any more, so players who arrived after a map was retired can never qualify.
- **Not filtering the player's matches to rotation maps.** Counting different maps over all their
  matches lets a retired map stand in for a missing rotation map, and a player with extra retired
  maps overshoots the target.
- **Target taken from `matches`.** Counting the rotation maps that appear in matches drops a new
  map nobody has played yet, so players who haven't played it qualify.
- **`NOT IN` in the double negation.** If any of a player's matches has no map, the list contains
  a NULL, `map_id NOT IN (…)` is never true, and the player qualifies having played almost
  nothing. Use `NOT EXISTS`.
- **Filtering rotation maps only in `HAVING`.** The qualification is right, but
  `rotation_matches` then counts matches on retired maps and custom lobbies too.

## In an interview

Name the pattern: "this is relational division". Then say which version you'll write and why the
count has to be `DISTINCT` and compared with the size of the divisor set, here the rotation. Ask
what happens if the rotation is empty: the counting query returns nobody, while the double
`NOT EXISTS` returns every player, and either can be the right answer.

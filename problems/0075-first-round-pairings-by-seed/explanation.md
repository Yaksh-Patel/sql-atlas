## Approach

The seeds can't be used directly: after withdrawals they have gaps, and "1st against 2nd" means
positions in the list of players still in the cup. So the first step is to give those players
fresh positions, per cup, in seed order:

```sql
ROW_NUMBER() OVER (PARTITION BY tournament_id ORDER BY seed) AS pos
```

Then every odd position (1, 3, 5…) opens a match, and its opponent is simply the next row in the
same cup. `LEAD` fetches that row's player in the same pass:

```sql
LEAD(player_id) OVER (PARTITION BY tournament_id ORDER BY seed) AS next_player
```

Keep only the rows where `pos % 2 = 1`. Positions 1 and 2 become match 1, 3 and 4 match 2, so
the match number is `(pos + 1) / 2` (integer division). In an odd field the last odd position
has no next row in its cup, so `LEAD` returns NULL: that row is the bye, and it is kept because
nothing filters on the opponent.

Two other shapes give the same result. A `LEFT JOIN` of the numbered list to itself on the same
cup and `pos + 1` pairs each odd position with its partner, and the `LEFT` keeps the bye. Or
group the numbered rows by `(tournament_id, (pos + 1) / 2)` and pick the odd and even member
with `MAX(player_id) FILTER (WHERE pos % 2 = 1)` and `… = 0`; a bye's group has no even member,
so that `MAX` is NULL.

## Common mistakes

- **Pairing by seed number.** `(seed + 1) / 2` as the match number works only while nobody has
  withdrawn. With seeds 1, 2, 4, 5 left, seed 4 lands in match 2 on its own and seed 5 in
  match 3. Number the remaining entrants first, then pair the numbers.
- **An inner self-join.** Joining position `n` to `n + 1` with `JOIN` drops the odd one out,
  because the bye has no partner row to join to. The same happens if `LEAD` is used and then
  filtered with `WHERE next_player IS NOT NULL`.
- **`LEAD` without `PARTITION BY`.** If only `ROW_NUMBER` is partitioned, `LEAD` runs across the
  whole table in cup order, and the last player of an odd cup is "paired" with the best seed of
  the next cup instead of getting a bye. Both windows need the same partition.
- **Listing each match twice.** Self-joining the two members of a match with
  `a.player_id <> b.player_id` returns the pair once each way round (and loses the bye). Join
  only from the odd position, or require `b.pos > a.pos`.
- **Drawing withdrawn players.** The `withdrawn_at IS NULL` filter has to come before the
  numbering: filtering after `ROW_NUMBER` leaves the gaps in the positions.

## In an interview

Ask what "seed order" means once players drop out; renumbering the remaining field is the usual
rule, and saying so shows you spotted the gaps. Mention that `LEAD` and `ROW_NUMBER` share one
window here, so you can write it once with a `WINDOW w AS (PARTITION BY tournament_id ORDER BY
seed)` clause, and that the seed is unique within a cup, which is what makes the order, and so
the draw, deterministic.

## Approach

Three steps: parse the lines, turn each kill into credits, then add up and rank.

**Parse.** One regular expression both decides whether a line is a kill line and pulls out the
handles. `regexp_match` returns the bracketed groups as a text array, or NULL when the line
doesn't match:

```sql
CROSS JOIN LATERAL regexp_match(l.line,
    '^\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \(assist: (\w+)\))?$') AS r(m)
```

`^` and `$` make the whole line match, which is what rules out chat lines (`Moss: …` has a colon
after the handle) and cut-off lines (something is always missing at the end). `\w+` matches a
handle: letters, digits and underscores. The weapon group is optional and not captured (`(?: …)`),
so the assister is always `m[3]`, whether or not a weapon came before it. Lower-case the three
handles straight away, so every comparison after this is case-insensitive.

Calling `regexp_match` in a `LATERAL` join runs it once per line. Written as a column of a
subquery, Postgres may copy the call into every place `m` is used and run the regex three or four
times per line.

**Credit.** Each kill line becomes up to three rows: a kill for the killer unless it is a fall
(`killer <> victim`), an assist for the assister when there is one, and a death for the victim.
`UNION ALL` them, never `UNION`, which would merge two identical credits into one.

**Add up and rank.** Group by match and handle and sum the three columns. Then:

```sql
RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC) AS position
```

Because every credit row carries a handle, everyone named in a kill line gets a row: players who
only died or only assisted have 0 kills rather than going missing.

## Common mistakes

- **`LIKE '% eliminated %'` and `split_part`.** Chat lines that mention an elimination pass the
  `LIKE`, cut-off lines too, and after a weapon the assister is not at a fixed word position
  (`with frost bow (assist: Cask)` puts `frost` in the 6th word). Validate the whole line first;
  after that, `split_part` is fine for the killer and the victim.
- **No `^` / `$`.** An unanchored pattern finds `kito eliminated me` inside a chat message and
  accepts `Kito eliminated Vex_7 (assist: Mo` as a kill without an assist.
- **Lower-casing only at the end.** If you group on the handles as written and call `lower()` in
  the final `SELECT`, `Vex_7` and `VEX_7` are still two players with half the stats each, and
  `Moss eliminated moss` passes `killer <> victim` and counts as a kill.
- **Falls as kills.** Without `killer <> victim`, a player who falls into lava scores a kill.
- **Assists as kills.** An assist is its own column; it doesn't add to `kills`.
- **Ranking by kills alone.** Players level on kills share a position even when one has more
  assists.
- **Starting from the killers.** A player with no kill, only deaths or assists, gets no row.

## In an interview

Say how you validate input before you extract from it: a strict, anchored pattern, and what
happens to lines that don't match (here they are ignored; in a real pipeline you would count
them, so that a logger change that breaks every line doesn't go unnoticed). Normalise case once,
early, instead of in every comparison.

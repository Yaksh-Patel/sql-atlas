## Approach

The report counts viewers by a pair of facts, so the work is to get to **one row per viewer** that
holds both. That takes three steps.

**1. Watch time per viewer, quarter and genre.** Join `plays` to `titles` for the genre, keep plays
that started from 1 January up to, but not including, 1 July 2025, and add up `seconds_watched`.
Keeping only plays with more than 0 seconds means a genre appears only if it was really watched, so
"no watch time" and "no row" become the same thing.

**2. The main genre.** Number each viewer's genres within a quarter and keep the first:

```sql
ROW_NUMBER() OVER (PARTITION BY viewer_id, quarter ORDER BY watched DESC, genre)
```

The second sort key is the statement's tie rule. A genre appears once per viewer and quarter, so
nothing is left undecided and each viewer has at most one main genre per quarter.

**3. Side by side.** Start from the first-quarter rows and look up the same viewer in the second:

```sql
LEFT JOIN main_genre q2 ON q2.viewer_id = q1.viewer_id AND q2.quarter = '2025-04-01'
```

The left side fixes who is in the report: everyone with a main genre in the first quarter, and
nobody else. A viewer with no second-quarter row gets a NULL, which `COALESCE` turns into `none`.
Then it is a plain count per pair. A good check: the `viewers` column adds up to the number of
viewers with a main genre in the first quarter.

You can skip the join. Once each viewer has at most one row per quarter, grouping by viewer with
`MAX(genre) FILTER (WHERE …)` per quarter puts both on one row; then drop viewers whose first
quarter is empty.

## Common mistakes

- **An inner join between the quarters.** Viewers who stopped watching vanish, and they are often
  the most interesting row in the table. Testing `q2.quarter` in `WHERE` after a `LEFT JOIN` does
  the same thing, because NULL never passes the test.
- **A full join.** It adds viewers who only arrived in the second quarter, who have no genre to move
  from.
- **Listing only the changes.** Without the viewers who stayed, you can't tell whether ten movers
  are most of the drama audience or a sliver of it.
- **Counting plays, or taking the longest one.** Five abandoned comedies are not more watching than
  one full film, and a genre watched in several sittings has to be added up. Totalling per title
  instead of per genre splits a genre's time in the same way.
- **Rounding to minutes first.** `seconds_watched / 60` drops up to 59 seconds from every play,
  enough to swap two close genres.
- **Ties.** `RANK` keeps every tied genre, so one viewer is counted two or three times. `ROW_NUMBER`
  without `genre` in the sort picks one of them by accident.
- **NULL at the top.** A genre whose plays all have unknown length sums to NULL, and Postgres puts
  NULL *first* in a descending sort. Filter those plays out, or sort with `NULLS LAST` and drop
  empty totals.
- **Quarter edges.** `BETWEEN '2025-01-01' AND '2025-06-30'` ends at 00:00 on 30 June and loses that
  day. `EXTRACT(QUARTER …)` on its own mixes in the same months of other years.

## In an interview

Before writing anything, ask what should happen to people who appear in only one of the two periods,
and how ties are settled; both change the numbers. Then mention that the next question is usually a
rate: dividing each count by its `from_genre` total, with a window `SUM(COUNT(*)) OVER (PARTITION BY
…)`, shows what share of each genre's audience stayed.

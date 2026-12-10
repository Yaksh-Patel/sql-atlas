# Interview-pattern checklist

Written 2026-12-10 for chunk 10f. These are the SQL **techniques** that interview practice sets
keep drilling, listed from general knowledge. A technique isn't anyone's content. Nothing here
was scraped, copied or paraphrased from LeetCode, DataLemur, StrataScratch or any other site
(CLAUDE.md non-negotiable 2). Every problem written from this list has its own scenario,
domain, data, wording and title.

Status: **covered** (problem ids), **partial** (touched, but not the main lesson of any problem),
**missing**. Coverage is checked against the reference solutions of 0001–0065, not only the
category tags (for example, no reference uses `LEAD`, `STRING_AGG`, `FIRST_VALUE`,
`ROLLUP`, `GREATEST`/`LEAST` or `SUM() OVER ()`).

Later batches: update the status column when a problem lands, and pick from the missing rows
first.

## Ranking and picking rows

| Technique | Status | Problems |
|---|---|---|
| Top N per group, ties kept | covered | 0002, 0030, 0033, 0054, 0064 |
| RANK vs DENSE_RANK vs ROW_NUMBER | covered | 0002, 0030, 0054 |
| Nth highest distinct value, NULL when there isn't one | **missing** | (10f) |
| First / latest row per group (ROW_NUMBER = 1, DISTINCT ON) | covered | 0022, 0029, 0057 |
| First and last value beside every row (FIRST_VALUE / LAST_VALUE and the default-frame trap) | **missing** | (10f) |
| Buckets with NTILE | covered | 0051 |
| Status as of a date | covered | 0022 |

## Row-to-row comparison

| Technique | Status | Problems |
|---|---|---|
| Previous row (LAG) | covered | 0018, 0024, 0044, 0056 |
| Next row (LEAD) | **missing** | (10f) |
| Pair or swap adjacent rows (1 with 2, 3 with 4, odd one out) | **missing** | (10f) |
| Strictly growing every period (no dips, missing periods count as 0) | **missing** | (10f) |
| Period-over-period change | covered (month); year-over-year partial | 0017 |

## Sequences, runs and intervals

| Technique | Status | Problems |
|---|---|---|
| Consecutive runs, N or more in a row | covered, most-practised | 0003, 0034 |
| Missing numbers in a sequence, reported as ranges | **missing** | (10f) |
| Merge overlapping intervals | covered | 0040 |
| Peak concurrency | covered | 0038 |
| Sessions from an event stream | covered | 0036 |
| Date spine with gaps filled | covered | 0017, 0021, 0026, 0065 |

## Running totals and shares

| Technique | Status | Problems |
|---|---|---|
| Running total | covered | 0017, 0037 |
| Running total that restarts | covered | 0017 (per year) |
| Running total up to a cap (which rows fit) | **missing** | (10f) |
| Moving average | covered | 0021 |
| Percent of total with SUM() OVER () | **missing** (0027 does it with a CTE) | (10f) |

## Medians and percentiles

| Technique | Status | Problems |
|---|---|---|
| Median with PERCENTILE_CONT / DISC | covered | 0025, 0036, 0047 |
| Median from a frequency table, without expanding the rows | **missing** | (10f) |

## Joins

| Technique | Status | Problems |
|---|---|---|
| Self-join, employee and manager | covered | 0005, 0028 |
| Same table joined twice in two roles, a filter on each | partial (0005, no filter on both sides) | (10f) |
| Pairs that appear in both directions / unordered pairs | covered | 0031, 0035 |
| No match (anti-join) | covered | 0006, 0033, 0050 |
| No match on either side (FULL OUTER, EXCEPT ALL) | covered | 0045, 0063 |
| Every combination, zeros included (CROSS JOIN, then LEFT JOIN) | partial (one-dimension spines only) | (10f) |
| Did all of X (relational division) | covered | 0043 |
| In A and B but not C | covered | 0011, 0060 |

## Grouping and reshaping

| Technique | Status | Problems |
|---|---|---|
| Pivot with conditional aggregation | covered | 0007, 0026, 0052 |
| Subtotals and a grand total (ROLLUP / GROUPING SETS, GROUPING()) | **missing** | (10f) |
| Values gathered into one ordered string (STRING_AGG) | **missing** | (10f) |
| Compare with the group average | covered | 0015, 0023 |
| Banded / tiered calculation (GREATEST / LEAST, CASE) | **missing** | (10f) |

## Duplicates and cleaning

| Technique | Status | Problems |
|---|---|---|
| Find duplicates | covered | 0013, 0048 |
| Keep one row per duplicate group | covered | 0022, 0057 |
| Rows to remove, and the row each one merges into | **missing** | (10f) |
| Text parsing with regex | covered | 0046, 0048, 0057, 0061 |
| JSON | covered | 0041, 0042, 0064 |

## Product questions

| Technique | Status | Problems |
|---|---|---|
| Hierarchy depth, organisation size (recursive) | covered | 0032, 0049, 0053 |
| Shortest path | covered | 0039 |
| Funnels | covered | 0019, 0047 |
| Cohort retention | covered | 0020, 0052 |
| Return after the first visit / order | covered | 0018, 0044 |
| People you may know | covered | 0033 |
| Bought together | covered | 0035 |
| Last-touch attribution | covered | 0029 |

## Batch 10f proposal (15 problems, 0066–0080)

One per missing row, one per partial row, and a second different-scenario problem for the
most-practised pattern (consecutive runs). Each domain gets one or two, so every domain ends
on 8. Difficulty 5 Easy / 7 Medium / 3 Hard.

| # | Diff | Domain | Working title | Technique |
|---|---|---|---|---|
| 1 | E | streaming | Cast list for each title, in billing order | STRING_AGG with ORDER BY; titles with no cast |
| 2 | E | finance | Each category's share of card spend | SUM() OVER (); integer division |
| 3 | E | logistics | Parcels that fit on the first van | running total up to a cap, tie-breaker |
| 4 | E | product-analytics | The runner-up daily active count | Nth highest distinct, NULL when none |
| 5 | E | healthcare | Doses by clinic and vaccine, zeros included | CROSS JOIN grid, then LEFT JOIN |
| 6 | M | finance | Gaps in cheque numbering | LEAD; missing numbers as ranges |
| 7 | M | hr | Headcount with subtotals | ROLLUP + GROUPING(); a real NULL department |
| 8 | M | e-commerce | Every order beside the customer's first and latest | FIRST_VALUE / LAST_VALUE frame trap |
| 9 | M | social | Reply rate where neither side is banned | same table joined twice, filter on each role |
| 10 | M | gaming | First-round pairings by seed | pair adjacent rows, bye for the odd one |
| 11 | M | marketing | Campaigns over budget three days running | consecutive runs, 2nd practice |
| 12 | M | product-analytics | Features that grew every month | strictly growing; empty months count as 0 |
| 13 | H | streaming | Median watch time from a histogram | median from counts, even totals |
| 14 | H | hr | Duplicate applicant records to merge | rows to remove + merge target |
| 15 | H | e-commerce | Tiered volume discount on order lines | banded calculation, GREATEST / LEAST |

Not in this batch: year-over-year change (partial via 0017), and more top-N practice (five
problems already).

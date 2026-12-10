# Interview-pattern checklist

Written 2026-12-10 for chunk 10f. These are the SQL **techniques** that interview practice sets
keep drilling, listed from general knowledge. A technique isn't anyone's content. Nothing here
was scraped, copied or paraphrased from LeetCode, DataLemur, StrataScratch or any other site
(CLAUDE.md non-negotiable 2). Every problem written from this list has its own scenario,
domain, data, wording and title.

Status: **covered** (problem ids), **partial** (touched, but not the main lesson of any problem),
**missing**. After batch 10f every row is covered except year-over-year change (partial); batch 10g covered that too, so every row is now covered. Coverage was first checked against the reference solutions of 0001–0065, not only the
category tags (for example, no reference then used `LEAD`, `STRING_AGG`, `FIRST_VALUE`,
`ROLLUP`, `GREATEST`/`LEAST` or `SUM() OVER ()`).

Later batches: update the status column when a problem lands, and pick from the missing rows
first.

## Ranking and picking rows

| Technique | Status | Problems |
|---|---|---|
| Top N per group, ties kept | covered | 0002, 0030, 0033, 0054, 0064 |
| RANK vs DENSE_RANK vs ROW_NUMBER | covered | 0002, 0030, 0054 |
| Nth highest distinct value, NULL when there isn't one | covered | 0069 |
| First / latest row per group (ROW_NUMBER = 1, DISTINCT ON) | covered | 0022, 0029, 0057 |
| First and last value beside every row (FIRST_VALUE / LAST_VALUE and the default-frame trap) | covered | 0073 |
| Buckets with NTILE | covered | 0051 |
| Status as of a date | covered | 0022 |

## Row-to-row comparison

| Technique | Status | Problems |
|---|---|---|
| Previous row (LAG) | covered | 0018, 0024, 0044, 0056 |
| Next row (LEAD) | covered | 0071, 0075 |
| Pair or swap adjacent rows (1 with 2, 3 with 4, odd one out) | covered | 0075 |
| Strictly growing every period (no dips, missing periods count as 0) | covered | 0077 |
| Period-over-period change | covered (month; year-over-year by month and on a partial year) | 0017, 0081, 0082 |

## Sequences, runs and intervals

| Technique | Status | Problems |
|---|---|---|
| Consecutive runs, N or more in a row | covered, most-practised | 0003, 0034, 0076 |
| Missing numbers in a sequence, reported as ranges | covered | 0071 |
| Merge overlapping intervals | covered | 0040, 0093 |
| Peak concurrency | covered | 0038 |
| Sessions from an event stream | covered | 0036, 0092 |
| Date spine with gaps filled | covered | 0017, 0021, 0026, 0065 |

## Running totals and shares

| Technique | Status | Problems |
|---|---|---|
| Running total | covered | 0017, 0037 |
| Running total that restarts | covered | 0017 (per year) |
| Running total up to a cap (which rows fit) | covered | 0068 |
| Moving average | covered | 0021 |
| Percent of total with SUM() OVER () | covered | 0067 |

## Medians and percentiles

| Technique | Status | Problems |
|---|---|---|
| Median with PERCENTILE_CONT / DISC | covered | 0025, 0036, 0047 |
| Median from a frequency table, without expanding the rows | covered | 0078 |

## Joins

| Technique | Status | Problems |
|---|---|---|
| Self-join, employee and manager | covered | 0005, 0028 |
| Same table joined twice in two roles, a filter on each | covered | 0074 |
| Pairs that appear in both directions / unordered pairs | covered | 0031, 0035 |
| No match (anti-join) | covered | 0006, 0033, 0050 |
| No match on either side (FULL OUTER, EXCEPT ALL) | covered | 0045, 0063 |
| Every combination, zeros included (CROSS JOIN, then LEFT JOIN) | covered | 0070 |
| Did all of X (relational division) | covered | 0043 |
| In A and B but not C | covered | 0011, 0060 |

## Grouping and reshaping

| Technique | Status | Problems |
|---|---|---|
| Pivot with conditional aggregation | covered | 0007, 0026, 0052 |
| Subtotals and a grand total (ROLLUP / GROUPING SETS, GROUPING()) | covered | 0072 |
| Values gathered into one ordered string (STRING_AGG) | covered | 0066 |
| Compare with the group average | covered | 0015, 0023 |
| Banded / tiered calculation (GREATEST / LEAST, CASE) | covered | 0080 |

## Duplicates and cleaning

| Technique | Status | Problems |
|---|---|---|
| Find duplicates | covered | 0013, 0048 |
| Keep one row per duplicate group | covered | 0022, 0057 |
| Rows to remove, and the row each one merges into | covered | 0079 |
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

## Batch 10f (15 problems, 0066–0080; approved and built 2026-12-10)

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

## Batch 10g (13 problems, 0081–0093; approved and built 2026-12-10)

Year-over-year (the last partial row), the five thinnest categories brought to 4 each (cohorts,
funnels, anti-joins, pivoting, JSON), one more each for set-ops, recursive CTEs and percentiles
(and subqueries via #7), and a second scenario for two much-practised patterns that have one
problem each (sessions from an event stream, merging overlapping intervals). Difficulty 5 Easy /
4 Medium / 4 Hard, pulling the site from 25 / 33 / 22 towards a third each. Every domain gets one;
finance, hr and social get two.

| # | Diff | Domain | Working title | Technique and trap |
|---|---|---|---|---|
| 1 | M | finance | Card spend against the same month last year | YoY by month. LAG(…, 12) is wrong when a month has no spend; a month with nothing last year gives NULL, not a division error |
| 2 | H | streaming | New subscriptions year to date against the same days last year | YoY on a partial year, per plan tier. Cut-off = latest date in the data, not the full last year or CURRENT_DATE; a tier with none in one year still shows (0, growth NULL); a 29 Feb cut-off |
| 3 | E | e-commerce | New and returning buyers each month | cohorts. First order taken over all time, not within the month; a buyer with several orders in a month counts once |
| 4 | H | gaming | Monthly retention triangle by install month | cohorts + pivoting (months 0–3 as columns). Month gap across a year end (not EXTRACT(MONTH) subtraction); observed but zero = 0.0, not yet observable = NULL |
| 5 | E | social | Onboarding checklist drop-off | funnels. Repeated events counted once per member; a step nobody reached still shows with 0 |
| 6 | H | healthcare | Referral to treatment, in order and on time | funnels + dates. Steps must happen in order within windows (assessment ≤ 14 days after referral, treatment ≤ 28 after assessment); counted per referral, not per patient; out-of-order rows don't count |
| 7 | E | hr | Staff missing mandatory training | anti-joins + subqueries. NOT IN against a list holding a NULL (contractor rows) returns nothing; completions of other courses don't count |
| 8 | M | marketing | Answers per question from JSON survey responses | JSON (jsonb_each_text over an object). Keys differ between survey versions; blank strings and JSON null aren't answers |
| 9 | M | logistics | Full location codes for warehouse bins | recursive CTE + strings: build "WH1-Z2-A07-S3-B12" from a parent tree. Path in root-to-leaf order; bins only (not every node); a node whose parent is missing is left out |
| 10 | E | product-analytics | Page load at the median and 90th percentile | percentiles per release. PERCENTILE_CONT not DISC, not AVG; timeouts (NULL) left out |
| 11 | E | finance | Contacts per customer across email and post | set-ops (UNION ALL, then count). The two tables have different column names; UNION silently drops repeat rows (two letters on the same day, or an email and a letter on the same day once the channel isn't selected) and undercounts; customers reached by one channel only still count |
| 12 | M | social | Conversations from direct messages | sessions, 2nd scenario + unordered pairs. A new conversation after 60+ minutes of quiet in either direction; A→B and B→A are one pair (LEAST/GREATEST); the exact 60-minute boundary |
| 13 | H | hr | Days on leave, overlaps counted once | merge intervals, 2nd scenario. Overlapping and back-to-back leave merged; inclusive day counts; leave crossing into 2026 clipped to 2025 |

After it: cohorts 4, funnels 4, anti-joins 4, pivoting 4, JSON 4, set-ops 5, recursive 5,
percentiles 5, subqueries 5.

**Approved by Yaksh 2026-12-10** with one change: #11 was "Customers reached by both email and
post" (INTERSECT), swapped for the UNION ALL problem above (my recommendation; INTERSECT was too
basic). #12 and #13 kept as proposed. **Built 2026-12-10** by seven parallel writers as
0081–0093 in list order (#1 → 0081 … #13 → 0093); final titles and judgment calls are in STATUS
under *Batch 10g*. Site after it: 93 problems, 30 Easy / 37 Medium / 26 Hard.

Study plans (placed as planned, blurb counts updated; #4 and #6 in the Hard set's renamed
*Medians, funnels, cohorts and growth*, #13 also under its *Streaks and islands*):
#5, #7, #10, #11 in *SQL basics*; #12 in *Window functions, start to finish*; #1, #2, #13 in
*Dates and time*; #3, #8 in *Interview warm-up*; #2, #4, #6, #13 in *The Hard set*.

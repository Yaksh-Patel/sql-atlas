# Interview-pattern checklist

Written 2026-12-10 for chunk 10f. These are the SQL **techniques** that interview practice sets
keep drilling, listed from general knowledge. A technique isn't anyone's content. Nothing here
was scraped, copied or paraphrased from LeetCode, DataLemur, StrataScratch or any other site
(CLAUDE.md non-negotiable 2). Every problem written from this list has its own scenario,
domain, data, wording and title.

Status: **covered** (problem ids), **partial** (touched, but not the main lesson of any problem),
**missing**. After batch 10f every row is covered except year-over-year change (partial); batch 10g covered that too, so every row is now covered. Batch 10h added new technique rows, marked *covered (10h)*. Coverage was first checked against the reference solutions of 0001–0065, not only the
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
| Relative standing within a group (PERCENT_RANK vs CUME_DIST, one-row groups) | covered (10h) | 0097 |
| Each group's top row in two periods, then a from–to count (movers) | covered (v1.2) | 0113 |
| Top N by growth, with a minimum base and tie rules | covered (v1.2) | 0119 |

## Row-to-row comparison

| Technique | Status | Problems |
|---|---|---|
| Previous row (LAG) | covered | 0018, 0024, 0044, 0056 |
| Next row (LEAD) | covered | 0071, 0075 |
| Pair or swap adjacent rows (1 with 2, 3 with 4, odd one out) | covered | 0075 |
| Strictly growing every period (no dips, missing periods count as 0) | covered | 0077 |
| Period-over-period change | covered (month; year-over-year by month and on a partial year) | 0017, 0081, 0082 |
| Two rolling periods set by the data's latest month, a fall past a threshold | covered (v1.2) | 0118 |
| First, returning and regular by the gap since the previous row | covered (v1.2) | 0117 |

## Sequences, runs and intervals

| Technique | Status | Problems |
|---|---|---|
| Consecutive runs, N or more in a row | covered, most-practised | 0003, 0034, 0076 |
| Missing numbers in a sequence, reported as ranges | covered | 0071 |
| Merge overlapping intervals | covered | 0040, 0093 |
| Peak concurrency | covered | 0038 |
| Sessions from an event stream | covered | 0036, 0092 |
| Date spine with gaps filled | covered | 0017, 0021, 0026, 0065 |
| Overlapping pairs by self-join (each pair once, back-to-back isn't an overlap) | covered (10h) | 0100 |
| Rolling active base with joins and leaves per day (stays from gaps) | covered (v1.2) | 0114 |

## Running totals and shares

| Technique | Status | Problems |
|---|---|---|
| Running total | covered | 0017, 0037 |
| Running total that restarts | covered | 0017 (per year) |
| Running total up to a cap (which rows fit) | covered | 0068 |
| Fewest rows that reach a share of the total (largest first, the crossing row counts) | covered (v1.2) | 0116 |
| Share of a trailing-window total on a full day × group grid | covered (v1.2) | 0115 |
| Moving average | covered | 0021 |
| Percent of total with SUM() OVER () | covered | 0067 |
| FIFO matching (running totals turned into unit ranges, overlap with LEAST / GREATEST) | covered (10h) | 0104 |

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
| No match (anti-join) | covered | 0006, 0033, 0050, 0096 (filter in ON, not WHERE) |
| No match, or a match with blank details (NULL, empty, spaces), told apart | covered (v1.2) | 0120 |
| No match on either side (FULL OUTER, EXCEPT ALL) | covered | 0045, 0063 |
| Every combination, zeros included (CROSS JOIN, then LEFT JOIN) | covered | 0070 |
| Did all of X (relational division) | covered | 0043 |
| In A and B but not C | covered | 0011, 0060 |
| As-of join on a validity history (half-open periods, NULL end = current) | covered (10h) | 0101 |

## Grouping and reshaping

| Technique | Status | Problems |
|---|---|---|
| Pivot with conditional aggregation | covered | 0007, 0026, 0052 |
| Subtotals and a grand total (ROLLUP / GROUPING SETS, GROUPING()) | covered | 0072 |
| Values gathered into one ordered string (STRING_AGG) | covered | 0066 |
| Qualify at one grain, report at a coarser one, as a top-three string with "+ N more" and a full total | covered (2026-12-25) | 0122 |
| Compare with the group average | covered | 0015, 0023 |
| N or more different values in a group (HAVING COUNT(DISTINCT …)) | covered (v1.2) | 0121 |
| Banded / tiered calculation (GREATEST / LEAST, CASE) | covered | 0080 |
| Weighted ratio (SUM / SUM, not the average of rates; NULLIF) | covered (10h) | 0094 |
| Fixed-width bands with empty bands shown (floor / width_bucket + generate_series) | covered (10h) | 0099 |
| Unpivot wide columns to rows (CROSS JOIN LATERAL (VALUES …)) | covered (10h) | 0102 |

## Duplicates and cleaning

| Technique | Status | Problems |
|---|---|---|
| Find duplicates | covered | 0013, 0048 |
| Keep one row per duplicate group | covered | 0022, 0057 |
| Rows to remove, and the row each one merges into | covered | 0079 |
| Text parsing with regex | covered | 0046, 0048, 0057, 0061 |
| JSON | covered | 0041, 0042, 0064 |
| Three-valued logic in filters (`<>` drops NULL; timestamp month ranges) | covered (10h) | 0098 |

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
| Linear (multi-touch) attribution with a lookback | covered (10h) | 0105 |
| A/B test readout (assignment time, users in both variants) | covered (10h) | 0095 |
| MRR bridge (new, expansion, contraction, churn, reactivation) | covered (10h) | 0107 |
| Connected components through shared keys (recursive, cycles) | covered (10h) | 0106 |
| Recursive calculation, not a tree walk (loan schedule) | covered (10h) | 0103 |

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
0081–0093 in list order (#1 → 0081 … #13 → 0093); final titles and judgment calls are in `docs/archive/STATUS-v1.md`
under *Batch 10g*. Site after it: 93 problems, 30 Easy / 37 Medium / 26 Hard.

Study plans (placed as planned, blurb counts updated; #4 and #6 in the Hard set's renamed
*Medians, funnels, cohorts and growth*, #13 also under its *Streaks and islands*):
#5, #7, #10, #11 in *SQL basics*; #12 in *Window functions, start to finish*; #1, #2, #13 in
*Dates and time*; #3, #8 in *Interview warm-up*; #2, #4, #6, #13 in *The Hard set*.

## Batch 10h (14 problems, 0094–0107; proposed and approved 2026-12-10)

Every checklist row is covered, so this batch adds **new techniques** (they become new rows once
built): weighted ratios, as-of joins on a price history, unpivoting, finding overlapping pairs,
bucketing with empty bands, PERCENT_RANK / CUME_DIST, FIFO matching, a recursive calculation
(not a tree walk), connected components with cycles, linear attribution and an MRR bridge. It
also lifts the thinnest categories (anti-joins, funnels, cohorts, pivoting to 5; filtering to 6)
and adds Hard problems where domains have few (finance, logistics and marketing have one each).
Difficulty 6 Easy / 3 Medium / 5 Hard, taking the site from 30 / 37 / 26 to 36 / 40 / 31.
Every domain gets one; e-commerce, gaming, logistics and marketing get two.

| # | Diff | Domain | Working title | Technique and trap |
|---|---|---|---|---|
| 1 | E | marketing | Click-through rate per campaign | weighted ratio: SUM(clicks) / SUM(impressions), not the AVG of daily rates; integer division gives 0; a campaign with no impressions gives NULL, not a division error (NULLIF) |
| 2 | E | product-analytics | Conversion by experiment variant | A/B readout (funnels). Users counted once per variant; users who landed in both variants left out; a purchase before assignment doesn't count |
| 3 | E | social | Members who went quiet in November | anti-join by month. Posted in October, nothing in November; the November filter in WHERE after a LEFT JOIN returns no one (it belongs in ON) |
| 4 | E | gaming | Where each player sits in the season | PERCENT_RANK vs CUME_DIST per region. Ties share a value; a region with one player gives 0, not an error |
| 5 | E | logistics | Shipments still open at the end of March | filtering and three-valued logic. `status <> 'delivered'` drops rows with a NULL status; `BETWEEN '2025-03-01' AND '2025-03-31'` on a timestamp misses the 31st after midnight |
| 6 | E | e-commerce | Orders by value band, empty bands included | bucketing: £25 bands from floor() or width_bucket, a value on an edge goes up, an open top band "200+", empty bands shown with 0 (generate_series) |
| 7 | M | healthcare | Double-booked clinicians | overlapping pairs by self-join (a.start < b.end AND b.start < a.end). Each pair once; back-to-back isn't an overlap; cancelled appointments left out |
| 8 | M | e-commerce | Order totals at the price in force | as-of join on a price history. `valid_to` NULL means still current; the end is exclusive; an order placed at the exact moment of a change takes the new price |
| 9 | M | hr | Review scores, from wide to long | unpivot four quarter columns (CROSS JOIN LATERAL (VALUES …)); quarters not reviewed (NULL) left out; each employee's best quarter, ties to the earliest |
| 10 | H | finance | A loan's repayment schedule | recursive calculation: interest rounded to the penny each month; the last payment is smaller and clears the balance exactly; the recursion stops at zero, never a negative balance |
| 11 | H | logistics | First-in, first-out cost of each dispatch | FIFO: running totals turn stock lots and dispatches into unit ranges, matched where they overlap (LEAST of ends − GREATEST of starts); a dispatch drawing on three lots; per item |
| 12 | H | marketing | Linear attribution across touches | each conversion's credit split evenly over the customer's touches in the 30 days before it; touches after it don't count; one touch can serve two conversions; credits per channel add up to the conversions |
| 13 | H | gaming | Accounts linked through shared devices | connected components by recursive CTE. Links run both ways and form cycles (UNION, not UNION ALL, or it never ends); each group named by its smallest account id; accounts on no shared device left out |
| 14 | H | streaming | Monthly recurring revenue movements | MRR bridge (cohorts): new, expansion, contraction, churned and reactivated per month; a subscriber back after a gap is reactivated, not new; churn lands in the month after the last payment; month gaps across a year end |

After it: anti-joins 5, funnels 5, cohorts 5, pivoting 5, filtering 6, percentiles 6, recursive
7. JSON stays at 4 (no JSON problem this time). Not in this batch: distinct users over a
rolling 7 days (a candidate if content resumes; it is paused at 107 problems, Yaksh 2026-12-10), DML problems (Yaksh said no). Study plans placed after
approval, blurb counts updated.

**Approved by Yaksh 2026-12-10** as proposed, no changes. **Built 2026-12-10** by seven
parallel writers as 0094–0107 in list order (#1 → 0094 … #14 → 0107); final titles and
judgment calls are in `docs/archive/STATUS-v1.md` under *Batch 10h*. Site after it: 107 problems, 36 Easy / 40
Medium / 31 Hard. One change to a trap: #13's "UNION ALL never ends" is a UNION ALL capped at 4
hops (the build can't kill a runaway query; the never-ending case is taught in the explanation).

Study plans: #1, #2, #3, #5, #6 in *SQL basics* (26); #4, #11, #12 in *Window functions*; #5,
#7, #8, #10, #14 in *Dates and time* (22); #2, #6, #7, #9 in *Interview warm-up* (25); the five
Hard in *The Hard set* (#10, #13 under *Recursion*; #12, #14 under *Medians, funnels, cohorts
and growth*; #11 under *Joins and overlaps*).

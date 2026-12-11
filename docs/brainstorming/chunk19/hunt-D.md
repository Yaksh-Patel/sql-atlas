Model: `claude-fable-5-2`

# Chunk 19, hunt D: problems 0043 to 0056

Run: `npm run -s hunt:traps -- --only 0043,0044,0045,0046,0047,0048,0049,0050,0051,0052,0053,0054,0055,0056`
→ `243 candidates in 14 problems: 206 caught, 37 holes (0 order-only), 0 errors` (93 s; nearly all of
it is 0049's generated test). Candidates are in `_hunt/<NNNN-slug>/`.

Of the 37 that pass: **9 real** (2 Medium, 7 Low), 8 correct, 15 untestable (wrong only on rows
the domain conventions rule out, or not catchable at all), 5 far-fetched. No High.

Every proposed test below was checked in a scratch copy of the problems (outside the repo) with
`build:problems --problems … --check` and `hunt:traps --problems …`: the reference, every `alt/`
and every existing trap behave as before, and the test catches the candidates named. All are
**new** test files; no existing expected output changes.

## Summary

| Problem | Candidates | Caught | Holes | Errors |
|---|---|---|---|---|
| 0043 every-map-in-rotation | 14 | 11 | 3 | 0 |
| 0044 back-after-two-weeks | 21 | 18 | 3 | 0 |
| 0045 stock-take-changes | 17 | 15 | 2 | 0 |
| 0046 clicks-per-campaign-tag | 17 | 14 | 3 | 0 |
| 0047 median-time-between-funnel-steps | 20 | 16 | 4 | 0 |
| 0048 shared-phone-numbers | 19 | 15 | 4 | 0 |
| 0049 reshare-chains | 17 | 15 | 2 | 0 |
| 0050 working-days-per-absence | 16 | 16 | 0 | 0 |
| 0051 card-spend-quartile-movers | 18 | 14 | 4 | 0 |
| 0052 revenue-retention-by-cohort | 19 | 16 | 3 | 0 |
| 0053 nested-gift-bundle-prices | 18 | 14 | 4 | 0 |
| 0054 rank-within-guild | 14 | 14 | 0 | 0 |
| 0055 members-by-posting-activity | 17 | 14 | 3 | 0 |
| 0056 time-since-previous-scan | 16 | 14 | 2 | 0 |
| **Total** | **243** | **206** | **37** | **0** |

## Real holes

### D-1. 0053 `null-price-any-component` — real, Medium

```sql
WITH RECURSIVE contents AS (
    SELECT bundle_id, component_id, quantity AS units
    FROM bundle_components
    UNION ALL
    SELECT c.bundle_id, bc.component_id, c.units * bc.quantity
    FROM contents c
    JOIN bundle_components bc ON bc.bundle_id = c.component_id
),
parts AS (
    SELECT c.bundle_id, c.component_id AS item_id, c.units, p.list_price, p.kind
    FROM contents c JOIN products p ON p.product_id = c.component_id
)
SELECT b.product_id AS bundle_id, b.name,
       CASE WHEN COUNT(i.item_id) > COUNT(i.list_price) THEN NULL
            ELSE COALESCE(SUM(i.units * i.list_price) FILTER (WHERE i.kind = 'item'), 0) END AS contents_price
FROM products b LEFT JOIN parts i ON i.bundle_id = b.product_id
WHERE b.kind = 'bundle'
GROUP BY b.product_id, b.name;
```

Wrong: "A bundle's own `list_price` plays no part", and only "any **item** inside a bundle … is
unpriced" makes it unknown. The check for a missing price runs over every component, nested
bundles included (the same slip as `bool_or(p.list_price IS NULL)` without the `kind = 'item'`
test in `alt/walk-from-each-bundle.sql`). Every bundle in every test, generated one included, has
a `list_price`, so it never shows.

**Fix**: new `tests/11-bundles-with-no-price-of-their-own.sql`:

```sql
-- name: Bundles with no price of their own
-- checks: A bundle's own list_price plays no part, blank or not: a bundle that hasn't been given a selling price is still priced from its contents and doesn't make the bundles holding it unknown.
INSERT INTO products VALUES
    (100, 'Beeswax tealight',  'item',    1.20),
    (101, 'Linen napkin',      'item',    6.50),
    (110, 'Tealight sleeve',   'bundle',  NULL),
    (111, 'Table for two',     'bundle', 24.00),
    (112, 'Mystery box',       'bundle',  NULL);
INSERT INTO bundle_components VALUES
    (110, 100, 6),
    (111, 110, 2),
    (111, 101, 2);
```

Reference: `110 → 7.20`, `111 → 27.40`, `112 → 0`. The candidate gives `111 → NULL`. It also
catches D-34 (`bundles-by-components-table`).

Rests on legal data: the schema lets a bundle's `list_price` be NULL, but
`problems/_domains/e-commerce.md` only says "An item's `list_price` may be NULL … a bundle's
`list_price` is the bundle's own selling price". If a bundle must always have a price, this is
untestable; otherwise add "(may be NULL too)" to that domain line with the test.

### D-2. 0051 `july-midnight-both` — real, Medium

```sql
WITH spend AS (
    SELECT a.customer_id,
           SUM(t.amount) FILTER (WHERE t.posted_at <= timestamp '2025-07-01') AS h1_spend,
           SUM(t.amount) FILTER (WHERE t.posted_at >= timestamp '2025-07-01') AS h2_spend
    FROM transactions AS t
    JOIN accounts AS a ON a.account_id = t.account_id
    WHERE a.account_type = 'credit_card' AND t.direction = 'debit'
      AND t.posted_at >= timestamp '2025-01-01' AND t.posted_at < timestamp '2026-01-01'
    GROUP BY a.customer_id
),
quartiles AS (
    SELECT customer_id,
           NTILE(4) OVER (ORDER BY h1_spend DESC, customer_id) AS h1_quartile,
           NTILE(4) OVER (ORDER BY h2_spend DESC, customer_id) AS h2_quartile
    FROM spend
    WHERE h1_spend IS NOT NULL AND h2_spend IS NOT NULL
)
SELECT customer_id, h1_quartile, h2_quartile, h1_quartile - h2_quartile AS places_moved
FROM quartiles
WHERE h1_quartile <> h2_quartile;
```

Wrong: "The first half (H1) runs from 1 January to 30 June 2025". An inclusive end (`<=`, or
`BETWEEN '2025-01-01' AND '2025-07-01'`) puts a purchase at exactly 00:00:00 on 1 July in both
halves. The sample and test 05 each have such a purchase, but adding it to H1 as well never
changes a quartile there. (The 0044 version of this slip was chunk 18's A-H4.)

### D-3. 0051 `excl-jan-first` — real, Low (chunk 18 L4 seed)

Same query as the reference with `t.posted_at > timestamp '2025-01-01'` for the start of the
year. Wrong: H1 "runs from 1 January". Still passes: no debit sits at 00:00:00 on 1 January 2025.

**Fix for D-2 and D-3**: new `tests/10-midnight-edges.sql` (instead of editing test 05, as
chunk 18 proposed):

```sql
-- name: Purchases at midnight
-- checks: A purchase at 00:00:00 on 1 January 2025 is in the first half, and one at 00:00:00 on 1 July is in the second half only.
INSERT INTO accounts VALUES
    (5061, 61, 'credit_card'),
    (5062, 62, 'credit_card'),
    (5063, 63, 'credit_card'),
    (5064, 64, 'credit_card');

INSERT INTO transactions VALUES
    (75001, 5061, 'debit', 900.00, '2025-01-01 00:00:00', 'New Year hotel'),
    (75002, 5061, 'debit', 100.00, '2025-03-12 13:20:00', 'Groceries'),
    (75003, 5062, 'debit', 800.00, '2025-02-08 10:05:00', 'Sofa'),
    (75004, 5063, 'debit', 600.00, '2025-04-21 16:30:00', 'Bicycle'),
    (75005, 5064, 'debit', 400.00, '2025-05-30 09:45:00', 'Train season ticket'),
    (75006, 5064, 'debit', 450.00, '2025-07-01 00:00:00', 'Concert tickets'),
    (75007, 5061, 'debit', 900.00, '2025-08-14 19:00:00', 'Flights'),
    (75008, 5062, 'debit', 700.00, '2025-09-02 11:15:00', 'Washing machine'),
    (75009, 5063, 'debit', 300.00, '2025-10-19 14:40:00', 'Restaurant');
```

Reference: `63, 3, 4, -1` and `64, 4, 3, 1`. D-2 gives `62, 3, 2, 1` and `64, 2, 3, -1`; D-3
gives `61, 4, 1, 3`, `62, 1, 2, -1` and `63, 2, 4, -2`.

### D-4. 0047 `first-by-event-id` — real, Low

```sql
WITH n AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY visitor_id, event_type ORDER BY event_id) AS rn
    FROM site_events
),
firsts AS (
    SELECT visitor_id,
           MIN(occurred_at) FILTER (WHERE event_type = 'ad_click') AS t1,
           MIN(occurred_at) FILTER (WHERE event_type = 'signup')   AS t2,
           MIN(occurred_at) FILTER (WHERE event_type = 'purchase') AS t3
    FROM n WHERE rn = 1 GROUP BY 1
)
SELECT 'click_to_signup' AS transition, COUNT(*) AS visitors,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM t2 - t1) / 60)::numeric, 1) AS median_minutes
FROM firsts WHERE t2 >= t1 AND t2 <= t1 + INTERVAL '7 days'
UNION ALL
SELECT 'signup_to_purchase', COUNT(*),
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM t3 - t2) / 60)::numeric, 1)
FROM firsts WHERE t2 >= t1 AND t2 <= t1 + INTERVAL '7 days' AND t3 >= t2 AND t3 <= t1 + INTERVAL '7 days'
ORDER BY transition;
```

Wrong: "their **earliest** click (T1), signup (T2) and purchase (T3)". Taking the event with the
smallest `event_id` as the first passes because in every test, generated one included, a visitor's
ids rise with time.

**Fix**: new `tests/11-event-ids-out-of-time-order.sql`:

```sql
-- name: Event ids out of time order
-- checks: A visitor's first event of a step is the earliest by occurred_at, even when a later repeat has a smaller event_id.
INSERT INTO site_events VALUES
    (1, 2001, 'ad_click', '2025-05-05 09:00:00'),
    (2, 2001, 'signup',   '2025-05-05 09:10:00'),
    (3, 2001, 'purchase', '2025-05-05 12:00:00'),
    (4, 2003, 'ad_click', '2025-05-05 13:00:00'),
    (5, 2002, 'ad_click', '2025-05-05 10:00:00'),
    (6, 2002, 'signup',   '2025-05-05 09:30:00'),
    (7, 2003, 'signup',   '2025-05-05 14:10:00'),
    (8, 2001, 'purchase', '2025-05-05 09:40:00'),
    (9, 2002, 'ad_click', '2025-05-05 09:00:00');
```

Reference: `click_to_signup, 3, 30.0` and `signup_to_purchase, 1, 30.0`. The candidate gives
`click_to_signup, 2, 40.0` and `signup_to_purchase, 1, 170.0`.

Rests on legal data: `problems/_domains/marketing.md` says only "Event ids start from 1" for
`site_events`; it doesn't say whether ids follow time (gaming and logistics say outright that
theirs don't). If event ids are meant to follow time, this is untestable; otherwise add a line
to the domain file (and perhaps to the statement) with the test.

### D-5. 0053 `depth-cap-4`, `depth-cap-5` — real, Low

The reference with the walk stopped after N levels (the same result as writing the levels out as
four or five chained joins instead of recursing):

```sql
WITH RECURSIVE contents AS (
    SELECT bundle_id, component_id, quantity AS units, 1 AS depth
    FROM bundle_components
    UNION ALL
    SELECT c.bundle_id, bc.component_id, c.units * bc.quantity, c.depth + 1
    FROM contents c
    JOIN bundle_components bc ON bc.bundle_id = c.component_id AND c.depth < 4   -- or 5
),
items AS (
    SELECT c.bundle_id, c.component_id AS item_id, c.units, p.list_price
    FROM contents c JOIN products p ON p.product_id = c.component_id
    WHERE p.kind = 'item'
)
SELECT b.product_id AS bundle_id, b.name,
       CASE WHEN COUNT(i.item_id) > COUNT(i.list_price) THEN NULL
            ELSE COALESCE(SUM(i.units * i.list_price), 0) END AS contents_price
FROM products b LEFT JOIN items i ON i.bundle_id = b.product_id
WHERE b.kind = 'bundle'
GROUP BY b.product_id, b.name;
```

Wrong: "every item inside it **at any depth**". No test nests more than four deep (test 02 and
the generated one both stop at four), so a hand-unrolled four-level answer passes a Hard
recursion problem. `depth-cap-3` is caught. Counted as two holes (D-5 for cap 4, D-6 for cap 5),
one fix.

**Fix**: new `tests/12-six-levels-deep.sql`:

```sql
-- name: Six levels deep
-- checks: Bundles nested six deep in a single line: the walk has to go all the way down, however many levels there are.
INSERT INTO products VALUES
    (100, 'Pressed-flower notecard', 'item',    1.50),
    (120, 'Stationer''s trunk',      'bundle', 60.00),
    (121, 'Desk drawer set',         'bundle', 55.00),
    (122, 'Letter writer''s case',   'bundle', 30.00),
    (123, 'Correspondence folio',    'bundle', 28.00),
    (124, 'Notecard sleeve trio',    'bundle', 12.00),
    (125, 'Notecard pair',           'bundle',  3.50);
INSERT INTO bundle_components VALUES
    (120, 121, 1),
    (121, 122, 2),
    (122, 123, 1),
    (123, 124, 1),
    (124, 125, 3),
    (125, 100, 2);
```

Reference: `125 → 3.00`, `124`, `123`, `122 → 9.00`, `121`, `120 → 18.00`. Cap 4 gives
`120 → 0` and `121 → 0`; cap 5 gives `120 → 0`.

### D-7. 0044 `lookback-from-december` — real, Low

```sql
WITH play_days AS (
    SELECT DISTINCT player_id, started_at::date AS play_day
    FROM sessions
    WHERE started_at >= '2023-12-01'
),
gaps AS (
    SELECT player_id, play_day,
           LAG(play_day) OVER (PARTITION BY player_id ORDER BY play_day) AS last_played_on
    FROM play_days
)
SELECT player_id, last_played_on, play_day AS returned_on, play_day - last_played_on AS days_away
FROM gaps
WHERE play_day - last_played_on >= 14
  AND play_day >= DATE '2024-01-01' AND play_day < DATE '2025-01-01'
ORDER BY returned_on, player_id;
```

Wrong: "The previous play day can be earlier". The statement's example ("last seen in December
2023") read as the rule: sessions before December 2023 are dropped, so a player away since
November looks new. In every test a 2024 return's previous play day is in December 2023 or later
(the generated data starts in November 2023 but never shows it). A cut at 18 December
(`lookback-two-weeks`) is caught by test 07.

**Fix**: new `tests/11-long-breaks.sql`:

```sql
-- name: Breaks of many months
-- checks: The previous play day can be any time earlier, not only the December before: a player last seen in June or November 2023 who comes back in 2024 is a return.
INSERT INTO sessions VALUES
    (51104, 3701, '2023-06-10 19:00:00', '2023-06-10 19:40:00'),
    (51101, 3701, '2024-02-03 20:15:00', '2024-02-03 21:00:00'),
    (51106, 3702, '2023-09-30 18:00:00', '2023-09-30 18:25:00'),
    (51102, 3702, '2023-11-20 21:30:00', '2023-11-20 22:10:00'),
    (51105, 3702, '2024-01-05 17:45:00', '2024-01-05 18:30:00'),
    (51103, 3703, '2023-12-20 20:00:00', '2023-12-20 20:50:00'),
    (51107, 3703, '2024-01-03 19:10:00', '2024-01-03 19:55:00');
```

Reference: `3703, 2023-12-20, 2024-01-03, 14`; `3702, 2023-11-20, 2024-01-05, 46`;
`3701, 2023-06-10, 2024-02-03, 238`. The candidate returns only the first row.

### D-8. 0043 `this-year-only` — real, Low

```sql
SELECT p.player_id, p.handle, COUNT(*) AS rotation_matches
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN maps    r ON r.map_id = m.map_id AND r.in_rotation
JOIN players p ON p.player_id = mp.player_id
WHERE m.started_at >= '2025-01-01'
GROUP BY p.player_id, p.handle
HAVING COUNT(DISTINCT m.map_id) = (SELECT COUNT(*) FROM maps WHERE in_rotation);
```

Wrong: "has played at least one arena match on every map in the current rotation": no date rule.
"Current rotation" read as "this year's matches". In every test the matches on rotation maps are
all in 2025 and the 2024 ones are all on retired maps, so the date filter changes nothing.

**Fix**: new `tests/09-older-rotation-matches.sql`:

```sql
-- name: Rotation maps played in earlier years
-- checks: A match on a rotation map counts whenever it was played: a player who covered part of the rotation in 2023 and 2024 still qualifies, and those matches are in rotation_matches.
INSERT INTO players VALUES
    (3701, 'heronwick'),
    (3702, 'larchbound'),
    (3703, 'sedgefire');

INSERT INTO maps VALUES
    (1, 'Saltmarsh Docks', true),
    (2, 'Cinder Quarry',   true),
    (3, 'Frostvault',      true),
    (4, 'Hollow Spire',    false);

INSERT INTO matches VALUES
    (800901, 1, 'ranked', '2023-11-18 20:00:00'),
    (800902, 2, 'casual', '2024-06-09 19:15:00'),
    (800903, 4, 'ranked', '2024-06-10 21:00:00'),
    (800904, 3, 'ranked', '2025-02-01 18:30:00'),
    (800905, 2, 'ranked', '2025-02-02 20:45:00'),
    (800906, 1, 'ranked', '2025-02-03 19:00:00'),
    (800907, 3, 'casual', '2025-02-04 22:10:00');

INSERT INTO match_players VALUES
    (800901, 3701, 'win'),
    (800902, 3701, 'loss'),
    (800903, 3701, 'win'),
    (800903, 3703, 'loss'),
    (800904, 3701, 'draw'),
    (800904, 3702, 'draw'),
    (800905, 3701, 'win'),
    (800905, 3702, 'loss'),
    (800906, 3702, 'win'),
    (800906, 3703, 'loss'),
    (800907, 3703, 'win');
```

Reference: `3701, heronwick, 4` and `3702, larchbound, 3`. The candidate returns only 3702.

### D-9. 0052 `data-end-with-signups` — real, Low

The reference with one CTE changed:

```sql
data_end AS (
    SELECT date_trunc('month', GREATEST((SELECT MAX(paid_at) FROM paid),
                                        (SELECT MAX(started_at) FROM subscriptions)))::date AS last_month
)
```

(full query in `_hunt/0052-revenue-retention-by-cohort/data-end-with-signups.sql`). Wrong: "The
**last month of data** is the month of the latest payment." In every test the latest
subscription start is in the same month as the latest payment or earlier, so a subscription
still on its free trial never moves the end of the data.

**Fix**: new `tests/11-trial-after-the-last-payment.sql`:

```sql
-- name: A trial started after the last payment
-- checks: The last month of data is the month of the latest payment: a subscription started later and not yet charged doesn't extend it.
INSERT INTO subscriptions VALUES
    (201, 21, 'basic',    '2025-01-06 09:00:00'),
    (202, 22, 'standard', '2025-02-11 20:30:00'),
    (203, 23, 'premium',  '2025-03-20 18:45:00');
INSERT INTO payments VALUES
    (9101, 201, '2025-01-06 09:00:00',  599),
    (9102, 201, '2025-02-06 09:00:00',  599),
    (9103, 202, '2025-02-11 20:30:00', 1099);
```

Reference: `2025-01-01, 1, 100.0, 100.0, NULL, NULL` and `2025-02-01, 1, 100.0, NULL, NULL,
NULL`. The candidate gives 0.0 for January's `month_2` and February's `month_1`.

## Correct answers (no test needed)

| Id | Problem | Candidate | Form | Note |
|---|---|---|---|---|
| D-10 | 0047 | `trunc-not-round` | `TRUNC(…, 1)` for `ROUND(…, 1)` | chunk 18 L6 seed; medians are whole or end in .5 |
| D-11 | 0048 | `zero-first-regex` | `'^(0\|0044\|\+44)'` | Postgres takes the longest alternative, so 0044 is still matched whole |
| D-12 | 0048 | `unanchored-prefix` | `'(\+44\|0044\|0)'` with no `^` | the first match is always at the start of a stripped number |
| D-13 | 0048 | `plus-44-zero` | `CASE` on `'00%'` → `'+' \|\| substr(s, 3)`, then `'0%'` → `'+44' \|\| substr(s, 2)` | a right answer; worth an `alt/` only if a third non-regex form is wanted |
| D-14 | 0048 | `trim-filter-raw` | blank test `trim(phone_number) <> ''` on the raw value | equivalent |
| D-15 | 0049 | `distinct-levels` | `COUNT(DISTINCT steps) - 1` for `MAX(steps)` | depths under an original have no gaps |
| D-16 | 0052 | `float-division` | `ROUND((rev_k::float8 / rev_0 * 100)::numeric, 1)` | same reasoning as A-15; worth an `alt/` if a rounding test is ever added |
| D-17 | 0056 | `justify-hours` | `justify_hours(scanned_at - LAG(…))` | timestamp subtraction already gives days and hh:mm:ss |

Full SQL for each is in `_hunt/`.

## Untestable (15)

Wrong in principle, but the row that would show it is ruled out by `problems/_domains/` or can't
be produced. Recommended: skip all, except the two optional explanation lines.

| Id | Problem | Candidate | Change from the reference | Why no test |
|---|---|---|---|---|
| D-18 | 0047 | `no-order-by` | final `ORDER BY transition` left out | the `UNION ALL` branches come out in order (passes reversed too) |
| D-19 | 0052 | `no-order-by` | final `ORDER BY m.cohort_month` left out | `GROUP BY cohort_month` sorts for `COUNT(DISTINCT …)` (passes reversed too) |
| D-20 | 0051 | `end-235959` | halves end at `<= '… 23:59:59'` | settled class (chunk 18 L7 seed): skip |
| D-21 | 0055 | `end-235959` | `posted_at <= '2025-10-31 23:59:59'`, `joined_at <= '2025-10-31 23:59:59'` | settled class: skip |
| D-22 | 0055 | `not-deactivated` | `account_status <> 'deactivated'` | status is `active` or `deactivated` only |
| D-23 | 0055 | `status-any-case` | `account_status ILIKE 'activ%'` | same |
| D-24 | 0043 | `count-distinct-start` | `rotation_matches` = `COUNT(DISTINCT m.started_at)` | a player can't be in two matches that start at the same moment |
| D-25 | 0044 | `lag-ordered-by-ended-at` | `LAG(started_at::date) OVER (… ORDER BY ended_at)` | one player's sessions don't overlap, so the two orders agree |
| D-26 | 0044 | `lookback-from-2023` | sessions before 2023-01-01 dropped before `LAG` | gaming timestamps are between 2023 and 2025 |
| D-27 | 0045 | `strips-inner-spaces` | `upper(replace(item_code, ' ', ''))` | codes are three letters, a hyphen and two digits: no inner spaces |
| D-28 | 0045 | `strips-all-whitespace` | `upper(regexp_replace(item_code, '\s+', '', 'g'))` | same |
| D-29 | 0046 | `lowercase-whole-url` | `substring(LOWER(landing_url) FROM '[?&]utm_campaign=([^&#]+)')` | parameter names are always lower case |
| D-30 | 0046 | `case-insensitive-name` | `'(?i)[?&]utm_campaign=…'` | same |
| D-31 | 0047 | `loose-event-names` | `event_type LIKE '%click%'`, `'%signup%'`, `'%purchase%'` | five event types, none of them a look-alike |
| D-32 | 0056 | `interval-as-text` | `(scanned_at - LAG(…))::text` | the grader compares values as text, so a text column that prints the same is accepted |

D-18, D-19: optional lines for *Common mistakes* in each `explanation.md`. 0047: "Leaving out the
final `ORDER BY` happens to pass because the two halves of the `UNION ALL` come out in the order
they are written; only `ORDER BY` guarantees it." 0052: "Leaving out the final `ORDER BY`
happens to pass because grouping by `cohort_month` sorts the rows on the way; only `ORDER BY`
guarantees the order."

D-29, D-30 note: the 0046 statement says "named exactly `utm_campaign`", which a reader could
take to mean `UTM_CAMPAIGN=` is not the tag. The domain rules that spelling out, so nothing to
change unless the statement should say names are always lower case (chunk 17 took that line out).

## Far-fetched (5): skip

| Id | Problem | Candidate | Change from the reference | Would need |
|---|---|---|---|---|
| D-33 | 0043 | `distinct-map-names` | `COUNT(DISTINCT r.name) = (SELECT COUNT(DISTINCT name) FROM maps WHERE in_rotation)` | two rotation maps with one name |
| D-34 | 0053 | `bundles-by-components-table` | bundles picked with `kind <> 'item' AND list_price IS NOT NULL` | a bundle with no `list_price` (D-1's test catches it) |
| D-35 | 0046 | `word-boundary` | `'\yutm_campaign=([^&#]+)'` | `utm_campaign=` in the path or the fragment |
| D-36 | 0049 | `depth-cap-20` | walk stopped with `s.steps < 20` | a chain of 21 reshares (`depth-cap-10` and four chained joins are caught) |
| D-37 | 0051 | `rounded-spend` | `NTILE(4) OVER (ORDER BY ROUND(h1_spend) DESC, customer_id)` | two totals within 50p of each other either side of a quartile boundary |

## Clean

- 0050: clean: 16 candidates, all caught.
- 0054: clean: 14 candidates, all caught.

(Every other problem has at least one passing candidate, but 0045, 0046, 0048, 0049, 0055 and
0056 have none judged real.)

## Group 5 seeds

- 0047 rounding can't matter (L6): `trunc-not-round` still passes (D-10) and is a correct
  answer; nothing to do.
- 0051 midnight on 1 January (L4): `excl-jan-first` still passes (D-3); the new test under D-2
  catches it without touching test 05.
- 0051 `<= '… 23:59:59'` (L7): still passes (D-20); settled, skip.

## Notes

- 0049's hunt takes about 90 s, nearly all in the generated test (2,500 posts); nothing timed
  out, but a correlated candidate there is slow to re-run.
- 0055: "replies included" can't be probed in this problem's schema (no `reply_to_post_id`, and
  `kind` is never `reply`); leaving out a kind (`no-polls`, `no-links`) is caught.

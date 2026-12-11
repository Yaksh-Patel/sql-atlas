Model: `claude-fable-5-2`

# Chunk 19, hunt A: problems 0001 to 0014

Run: `npm run -s hunt:traps -- --only 0001,0002,0003,0004,0005,0006,0007,0008,0009,0010,0011,0012,0013,0014`
→ `202 candidates in 14 problems: 158 caught, 44 holes (0 order-only), 0 errors`.
Candidates are in `_hunt/<NNNN-slug>/`.

Of the 44 that pass: **14 real** (2 Medium, 12 Low), 6 correct, 17 untestable (wrong only on rows
the domain conventions rule out, or not catchable at all), 7 far-fetched. No High.

Every proposed test below was checked in a scratch copy of the problems (outside the repo) with
`--problems`: the reference and every `alt/` pass it, and it catches the candidates named. All are
**new** test files; no existing expected output changes.

## Summary

| Problem | Candidates | Caught | Holes | Errors |
|---|---|---|---|---|
| 0001 delivered-revenue-by-payment-method | 17 | 7 | 10 | 0 |
| 0002 top-two-products-per-category | 16 | 11 | 5 | 0 |
| 0003 longest-activity-streak | 20 | 20 | 0 | 0 |
| 0004 department-headcount-and-pay | 14 | 9 | 5 | 0 |
| 0005 employees-and-their-managers | 14 | 13 | 1 | 0 |
| 0006 accounts-quiet-in-march | 14 | 11 | 3 | 0 |
| 0007 credits-and-debits-per-account | 14 | 13 | 1 | 0 |
| 0008 longest-documentaries | 14 | 10 | 4 | 0 |
| 0009 unique-viewers-per-title | 13 | 10 | 3 | 0 |
| 0010 late-deliveries | 14 | 12 | 2 | 0 |
| 0011 drivers-at-two-depots | 12 | 11 | 1 | 0 |
| 0012 no-show-rate-by-provider | 14 | 13 | 1 | 0 |
| 0013 unique-patients-per-clinic | 13 | 8 | 5 | 0 |
| 0014 valid-clicks-per-campaign | 13 | 10 | 3 | 0 |
| **Total** | **202** | **158** | **44** | **0** |

## Real holes

### A-1. 0001 `sum-distinct` — real, Medium

```sql
SELECT COALESCE(payment_method, 'unknown') AS payment_method, COUNT(*) AS orders, SUM(DISTINCT amount) AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY 1;
```

Wrong: "`revenue` | total `amount` of those orders". Two delivered orders of the same amount with
the same method are added once. No test has two such orders (0002 and 0007 already catch the
same habit).

### A-2. 0001 `count-distinct-amount` — real, Low

```sql
SELECT COALESCE(payment_method, 'unknown') AS payment_method, COUNT(DISTINCT amount) AS orders, SUM(amount) AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY 1;
```

Wrong: "`orders` | number of delivered orders paid this way". Same missing data as A-1.

**Fix for A-1 and A-2**: new `tests/07-equal-amounts.sql`:

```sql
-- name: Orders of the same amount
-- checks: Two delivered orders of the same amount with the same method are two orders and both amounts are added.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', 'card',   25.00, '2024-10-01 09:00:00'),
    (1001, 2, 'delivered', 'card',   25.00, '2024-10-01 09:30:00'),
    (1002, 3, 'delivered', 'card',   40.00, '2024-10-02 11:00:00'),
    (1003, 4, 'delivered', NULL,     12.50, '2024-10-02 15:20:00'),
    (1004, 5, 'delivered', NULL,     12.50, '2024-10-03 08:45:00'),
    (1005, 6, 'cancelled', 'paypal', 25.00, '2024-10-03 17:10:00');
```

Reference: `card, 3, 90.00` and `unknown, 2, 25.00`. A-1 gives `card, 3, 65.00` / `unknown, 2,
12.50`; A-2 gives `card, 2, 90.00` / `unknown, 1, 25.00`.

### A-3. 0002 `revenue-in-any-category` — real, Medium

```sql
WITH revenue AS (
    SELECT p.category, p.product_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk FROM revenue
)
SELECT category, product_id, revenue
FROM revenue
WHERE revenue IN (SELECT revenue FROM ranked WHERE rnk <= 2);
```

Wrong: "every product whose revenue is one of the two highest distinct revenue amounts **in that
category**". The `IN` has no category match, so a third-place product is kept when its revenue
equals a top-two amount of another category. In every test the lower-ranked revenues never equal
another category's top amounts. (`alt/top-levels-join.sql` with the `l.category = r.category`
condition left out is the same slip.)

**Fix**: new `tests/10-same-amount-elsewhere.sql`:

```sql
-- name: A third-place revenue that is a top amount elsewhere
-- checks: A product's revenue is compared only inside its own category, even when the same amount is a top-two amount in another one.
INSERT INTO products VALUES
    (100, 'Dutch oven',     'kitchen',  100.00),
    (101, 'Carving board',  'kitchen',   40.00),
    (102, 'Salt cellar',    'kitchen',   20.00),
    (110, 'Clip-on lamp',   'lighting',  30.00),
    (111, 'Fairy lights',   'lighting',  25.00);
INSERT INTO order_items VALUES
    (9101, 100, 1, 100.00),
    (9102, 101, 2,  40.00),
    (9103, 102, 3,  20.00),
    (9104, 110, 2,  30.00),
    (9105, 111, 2,  25.00);
```

Reference: kitchen 100 (100.00), 101 (80.00); lighting 110 (60.00), 111 (50.00). The candidate
adds kitchen 102 (60.00).

### A-4, A-5. 0004 `future-leaving-date`, `left-before-today` — real, Low

```sql
-- future-leaving-date
SELECT department_id, COUNT(*) AS headcount, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE (left_on IS NULL OR left_on > CURRENT_DATE) AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 3;

-- left-before-today
SELECT department_id, COUNT(*) AS headcount, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE COALESCE(left_on, DATE '9999-12-31') > CURRENT_DATE AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 3;
```

Wrong: "A person **still works here** when `left_on` is NULL." Every `left_on` in the tests is
in the past, so a "hasn't left yet" reading passes. It also makes the answer depend on the clock.

**Fix**: new `tests/08-future-leaving-date.sql` (optional wording to go with it, after "when
`left_on` is NULL": "any date there, even a future one, means they are treated as having left"):

```sql
-- name: Leaving dates already recorded
-- checks: Anyone with a left_on date counts as a leaver, whatever the date; only NULL means still here.
INSERT INTO employees VALUES
    (1, 'Mabel Okoye',   30, 64000.00, '2019-05-13', NULL),
    (2, 'Stellan Roos',  30, 66000.00, '2021-08-02', NULL),
    (3, 'Inez Calder',   30, 90000.00, '2017-02-20', '2099-12-31'),
    (4, 'Otis Wren',     30, 95000.00, '2016-11-07', '2099-12-31'),
    (5, 'Petra Lindh',   40, 51000.00, '2020-10-19', NULL),
    (6, 'Rohan Bedi',    40, 53000.00, '2022-04-04', NULL),
    (7, 'Sanne Vos',     40, 55000.00, '2023-07-10', NULL),
    (8, 'Teo Marsh',     40, 99000.00, '2015-09-01', '2099-12-31');
```

Reference: `40, 3, 53000.00`. Both candidates give `30, 4, 78750.00` and `40, 4, 64500.00`.
If a future `left_on` is judged not to be legal data, the verdict becomes untestable: skip.

### A-6. 0004 `count-distinct-names` — real, Low

```sql
SELECT department_id, COUNT(DISTINCT full_name) AS headcount, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE left_on IS NULL AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(DISTINCT full_name) >= 3;
```

Wrong: "`headcount` | number of people in it who still work here". Two people can share a name
(0005 says so for the same table). No test has two current staff with one name in a department.

**Fix**: new `tests/07-shared-names.sql`:

```sql
-- name: Two people with the same name
-- checks: Headcount counts people, not names: a department of three where two share a name still has 3.
INSERT INTO employees VALUES
    (1, 'Alex Morgan',   10, 52000.00, '2020-03-02', NULL),
    (2, 'Alex Morgan',   10, 61000.00, '2022-09-12', NULL),
    (3, 'Bryn Castell',  10, 58000.00, '2021-06-21', NULL),
    (4, 'Dara Flynn',    20, 47000.00, '2023-01-16', NULL),
    (5, 'Dara Flynn',    20, 49500.00, '2024-02-05', NULL);
```

Reference: `10, 3, 57000.00`. The candidate returns no rows.

### A-7, A-8, A-9. 0014 `after-start-date-only`, `first-thirty-days`, `distinct-click-times` — real, Low

```sql
-- after-start-date-only
SELECT c.campaign_id, c.name, COUNT(k.click_id) AS clicks
FROM campaigns c
LEFT JOIN clicks k ON k.campaign_id = c.campaign_id AND NOT k.is_bot AND k.clicked_at >= c.start_date
GROUP BY c.campaign_id, c.name;

-- first-thirty-days
SELECT c.campaign_id, c.name, COUNT(k.click_id) AS clicks
FROM campaigns c
LEFT JOIN clicks k ON k.campaign_id = c.campaign_id AND NOT k.is_bot
     AND k.clicked_at < c.start_date + 30
GROUP BY c.campaign_id, c.name;

-- distinct-click-times
SELECT c.campaign_id, c.name, COUNT(DISTINCT k.clicked_at) AS clicks
FROM campaigns c
LEFT JOIN clicks k ON k.campaign_id = c.campaign_id AND NOT k.is_bot
GROUP BY c.campaign_id, c.name;
```

Wrong: "how many valid clicks (`is_bot` false) it has received". The statement puts no date rule
on a click, and two clicks in one second are two clicks. In the tests every click is within 30
days after `start_date` and no campaign has two valid clicks in the same second. The first two
are over-thinking the unused `start_date` column (the 30-day one is close to far-fetched); the
third is a habitual `DISTINCT`.

**Fix (all three)**: new `tests/07-click-timing.sql`:

```sql
-- name: Clicks at the same second, before the start date and long after it
-- checks: Every valid click counts: two in the same second are two clicks, and a click's date relative to start_date doesn't matter.
INSERT INTO campaigns VALUES
    (1, 'Bare-root roses', 'search', '2025-02-10'),
    (2, 'Seed potatoes',   'email',  '2025-02-17'),
    (3, 'Cold frame kits', 'social', '2025-03-03');

INSERT INTO clicks VALUES
    (10000, 1, '2025-02-10 09:00:00', false),
    (10001, 1, '2025-02-10 09:00:00', false),
    (10002, 1, '2025-02-10 09:00:00', true),
    (10003, 2, '2025-02-16 18:30:00', false),
    (10004, 2, '2025-02-17 07:05:12', false),
    (10005, 3, '2025-03-04 10:10:10', false),
    (10006, 3, '2025-04-20 16:45:00', false);
```

Reference: 2, 2, 2. `distinct-click-times` gives campaign 1 → 1; `after-start-date-only` gives
campaign 2 → 1; `first-thirty-days` gives campaign 3 → 1. If a click before `start_date` is
judged not legal, drop row 10003's early date (then A-7 is untestable) and keep the rest.

### A-10, A-11. 0009 `plays-distinct-start`, `group-by-name` — real, Low

```sql
-- plays-distinct-start
SELECT t.title_id, t.name, COUNT(DISTINCT p.viewer_id) AS unique_viewers, COUNT(DISTINCT p.started_at) AS plays
FROM titles t LEFT JOIN plays p ON p.title_id = t.title_id
GROUP BY t.title_id, t.name;

-- group-by-name
SELECT MIN(t.title_id) AS title_id, t.name, COUNT(DISTINCT p.viewer_id) AS unique_viewers, COUNT(p.play_id) AS plays
FROM titles t LEFT JOIN plays p ON p.title_id = t.title_id
GROUP BY t.name;
```

Wrong: "`plays` | total number of plays of it" (two viewers starting in the same second are two
plays), and "One row per title in `titles`" (the streaming conventions say names need not be
unique; no test, not even the generated one, has a repeated name or a shared start second on one
title). `group-by-name` is close to far-fetched (Postgres forces the `MIN`), but the same test
row covers it, as 0014's test 05 does for campaigns.

**Fix (both)**: new `tests/07-same-moment-same-name.sql`:

```sql
-- name: Plays at the same moment, and a remake
-- checks: Two viewers starting a title in the same second are two plays; two titles that share a name stay separate rows.
INSERT INTO titles VALUES
    (550, 'Harbour Lights'),
    (551, 'Harbour Lights'),
    (552, 'Salt Wind');

INSERT INTO plays VALUES
    (401, 21, 550, '2024-05-01 20:00:00'),
    (402, 22, 550, '2024-05-01 20:00:00'),
    (403, 23, 550, '2024-05-02 21:15:00'),
    (404, 21, 551, '2024-05-03 19:30:00'),
    (405, 24, 552, '2024-05-03 19:30:00');
```

Reference: `550, 3, 3`; `551, 1, 1`; `552, 1, 1`. `plays-distinct-start` gives 550 → 2 plays;
`group-by-name` returns two rows (`550, Harbour Lights, 3, 4`).

### A-12. 0006 `march-from-2025-on` — real, Low

```sql
SELECT a.account_id, a.account_type
FROM accounts a
WHERE NOT EXISTS (
    SELECT 1 FROM transactions t
    WHERE t.account_id = a.account_id
      AND EXTRACT(MONTH FROM t.posted_at) = 3 AND t.posted_at >= '2025-01-01'
);
```

Wrong: "Activity in any other month, including March of another year, doesn't matter." Test 05
has March 2024 and 2023 but no **later** March, so an open-ended year passes.

**Fix**: new `tests/08-march-next-year.sql`:

```sql
-- name: Busy in a later March
-- checks: A transaction in March 2026 doesn't count as March 2025 either.
INSERT INTO accounts VALUES
    (5001, 1, 'current'),
    (5002, 2, 'savings'),
    (5003, 3, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5001, 'debit',   48.00, '2026-03-10 12:00:00', 'Groceries'),
    (70002, 5002, 'credit', 300.00, '2025-03-10 12:00:00', 'Transfer in'),
    (70003, 5003, 'debit',   19.99, '2026-03-31 23:59:59', 'Subscription');
```

Reference: 5001 and 5003. The candidate returns no rows. (The finance conventions should allow
2026 dates; if not, this is untestable.)

### A-13. 0006 `end-235959` — real, Low (chunk 18 L7 seed)

```sql
SELECT a.account_id, a.account_type
FROM accounts a
WHERE NOT EXISTS (
    SELECT 1 FROM transactions t
    WHERE t.account_id = a.account_id
      AND t.posted_at >= '2025-03-01' AND t.posted_at <= '2025-03-31 23:59:59'
);
```

Wrong: "up to, but not including, 00:00:00 on 1 April 2025". Still passes: every test time is a
whole second. It is catchable with one fractional-second row; chunk 18 recommended not bothering,
and that still seems right. If wanted, new `tests/09-last-half-second.sql`:

```sql
-- name: The last half second of March
-- checks: A transaction at 23:59:59.5 on 31 March is still in March.
INSERT INTO accounts VALUES
    (5001, 1, 'current'),
    (5002, 2, 'savings');

INSERT INTO transactions VALUES
    (70001, 5001, 'debit',  9.99, '2025-03-31 23:59:59.5', 'Subscription'),
    (70002, 5002, 'credit', 1.20, '2025-04-01 00:00:00',   'Interest');
```

Reference: 5002. The candidate returns 5001 and 5002.

### A-14. 0013 `null-keyed-by-time` — real, Low

```sql
SELECT clinic_id,
       COUNT(DISTINCT COALESCE(lower(trim(email)), registered_at::text)) AS patients
FROM patients GROUP BY clinic_id;
```

Wrong: "A record with no email … is a patient of its own." Two no-email records registered at
the same moment at one clinic merge. No test (the generated one included) has such a pair.
(`null-keyed-by-day`, the date version, is already caught by test 04.)

**Fix**: new `tests/08-no-email-same-moment.sql`:

```sql
-- name: Two no-email records at the same moment
-- checks: Records with no email are separate patients even when they were registered at the same time.
INSERT INTO patients VALUES
    (1000, 4, NULL,                    '2025-02-03 09:00:00'),
    (1001, 4, NULL,                    '2025-02-03 09:00:00'),
    (1002, 4, 'noor.aziz@example.com', '2025-02-03 09:00:00'),
    (1003, 5, NULL,                    '2025-02-03 09:00:00');
```

Reference: `4, 3` and `5, 1`. The candidate gives `4, 2`.

## Correct answers (no test needed)

### A-15. 0012 `float-then-round` — correct

```sql
SELECT provider_id,
       ROUND((COUNT(*) FILTER (WHERE status = 'no_show')::float8 / COUNT(*) * 100)::numeric, 1) AS no_show_pct
FROM appointments
WHERE status IN ('completed', 'no_show')
GROUP BY provider_id;
```

A common learner form (`::float` division, cast back to numeric to round). The double→numeric
cast uses the shortest text form, so 6.25 and 12.5 round as the reference does. Worth adding as
an `alt/` (`float-division.sql`): it is the form most likely to be broken by a future rounding
test.

### A-16. 0004 `float-average` — correct

```sql
SELECT department_id, COUNT(*) AS headcount, ROUND(AVG(salary::float8)::numeric, 2) AS avg_salary
FROM employees
WHERE left_on IS NULL AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 3;
```

Same reasoning; test 06's 50000.005 comes out as 50000.01. Not worth an alt.

### A-17. 0007 `float-sums` — correct

```sql
SELECT account_id,
       SUM(CASE WHEN direction = 'credit' THEN amount::float8 ELSE 0 END) AS total_credits,
       SUM(CASE WHEN direction = 'debit' THEN amount::float8 ELSE 0 END) AS total_debits,
       SUM(CASE WHEN direction = 'credit' THEN amount::float8 ELSE -amount::float8 END) AS net_flow
FROM transactions WHERE account_id IS NOT NULL GROUP BY account_id;
```

Float columns compare within the grader's tolerance by design. No alt.

### A-18. 0010 `late-after-235959` — correct

```sql
SELECT shipment_id, promised_date, delivered_at, delivered_at::date - promised_date AS days_late
FROM shipments
WHERE delivered_at > promised_date + TIME '23:59:59';
```

It follows the statement's own words ("Any time on the promised date itself, up to 23:59:59, is
on time; 00:00 on the next day is already late"). It differs from the reference only at
23:59:59.5, which that sentence doesn't place. No change; no alt.

### A-19. 0013 `empty-email-as-missing` — correct (chunk 18 L5 seed)

```sql
SELECT clinic_id,
       COUNT(DISTINCT NULLIF(lower(trim(email)), '')) + COUNT(*) FILTER (WHERE NULLIF(trim(email), '') IS NULL) AS patients
FROM patients GROUP BY clinic_id;
```

Still passes, and is now right: the statement says an email "is never empty or only spaces".

### A-20. 0013 `strips-inner-spaces` — correct

```sql
SELECT clinic_id,
       COUNT(DISTINCT lower(replace(email, ' ', ''))) + COUNT(*) FILTER (WHERE email IS NULL) AS patients
FROM patients GROUP BY clinic_id;
```

"Emails have no other differences worth cleaning", so there are no inner spaces to remove. No alt.

## Untestable (17)

Wrong in principle, but the row that would show it is ruled out by the domain conventions
(`problems/_domains/`) or can't be produced. Recommended: skip all; one optional explanation
line (A-21). The change from the reference is shown; the full SQL is in `_hunt/`.

| Id | Problem | Candidate | Change from the reference | Why no test |
|---|---|---|---|---|
| A-21 | 0008 | `outer-order-loses-tie-break` | right five via `ROW_NUMBER() OVER (ORDER BY runtime_minutes DESC, title_id)`, then final `ORDER BY runtime_minutes DESC` | the rows reach the final sort already in the right order, so Postgres keeps it (passes reversed too) |
| A-22 | 0001 | `status-blacklist` | `WHERE status NOT IN ('cancelled','pending','shipped','returned')` | status is one of five values |
| A-23 | 0001 | `status-like-prefix` | `WHERE status LIKE 'deliver%'` | same |
| A-24 | 0001 | `status-like-contains` | `WHERE status LIKE '%delivered%'` | same |
| A-25 | 0001 | `case-insensitive-status` | `WHERE LOWER(status) = 'delivered'` | statuses are lower case |
| A-26 | 0001 | `lowercased-method` | `COALESCE(LOWER(payment_method), 'unknown')` | methods are four lower-case values |
| A-27 | 0001 | `empty-string-as-unknown` | `COALESCE(NULLIF(TRIM(payment_method), ''), 'unknown')` | method is one of four values or NULL |
| A-28 | 0001 | `conditional-having-revenue` | `FILTER (WHERE status = 'delivered')` on both aggregates, no `WHERE`, `HAVING SUM(amount) FILTER (…) > 0` | amounts are 2.50 to 900.00, never 0 |
| A-29 | 0001 | `positive-amount-only` | `WHERE status = 'delivered' AND amount > 0` | same |
| A-30 | 0002 | `left-join-zero-positive` | `LEFT JOIN`, `COALESCE(SUM(…), 0)`, rank over `WHERE revenue > 0` | no 0.00 prices |
| A-31 | 0002 | `positive-quantity-only` | `WHERE oi.quantity > 0 AND oi.unit_price > 0` in the revenue step | same |
| A-32 | 0004 | `positive-department` | `department_id > 0` for `IS NOT NULL` | ids are positive |
| A-33 | 0005 | `not-own-manager` | `ON m.employee_id = e.manager_id AND m.employee_id <> e.employee_id` | reporting lines have no cycles |
| A-34 | 0006 | `unmatched-hide-as-zero` | `account_id NOT IN (SELECT COALESCE(account_id, 0) …)` | ids are positive |
| A-35 | 0008 | `genre-ilike` | `genre ILIKE '%doc%'` | only `documentary` of the six genres matches |
| A-36 | 0008 | `zero-runtime-as-missing` | `runtime_minutes > 0` for `IS NOT NULL` | runtimes are 20 to 200 or NULL |
| A-37 | 0009 | `plays-distinct-viewer-start` | `plays` = `COUNT(DISTINCT (p.viewer_id, p.started_at))` | one viewer can't start one title twice in the same second |

A-21, optional line for 0008 `explanation.md` → Common mistakes: "Sorting the final five by
`runtime_minutes` alone happens to pass because they arrive already in order; the tie-break on
`title_id` still belongs in the last `ORDER BY`, since only that clause fixes the output order."

A-22 note: the 0001 statement never lists the statuses (only the hints do). Nothing to change
unless the statement should name them.

## Far-fetched (7): skip

| Id | Problem | Candidate | Change from the reference | Would need |
|---|---|---|---|---|
| A-38 | 0002 | `rank-on-rounded` | `DENSE_RANK() … ORDER BY ROUND(revenue) DESC` | two revenues in a category that differ by pennies |
| A-39 | 0002 | `group-by-name` | `MIN(p.product_id)`, `GROUP BY p.category, p.name` | two sold products with one name in a category |
| A-40 | 0008 | `tie-id-as-text` | `ORDER BY runtime_minutes DESC, title_id::text` | a runtime tie between a 3-digit and a 4-digit id |
| A-41 | 0010 | `hours-rounded-then-days` | `(EXTRACT(EPOCH FROM delivered_at - promised_date) / 3600)::int / 24` | a late hand-over after 23:30 |
| A-42 | 0011 | `harbourside-first` | self-join with `h.run_date <= m.run_date` | a driver whose only Harbourside run is after every Millbrook run |
| A-43 | 0013 | `strips-dots` | `replace(lower(trim(email)), '.', '')` | `a.b@x` and `ab@x` at one clinic |
| A-44 | 0013 | `local-part-only` | `split_part(lower(trim(email)), '@', 1)` | one local part at two domains in a clinic |

## Clean

- 0003: clean: 20 candidates, all caught.

(Every other problem has at least one passing candidate, but 0005, 0007, 0008, 0010, 0011 and
0012 have none judged real.)

## Group 5 seeds

- 0006 `<= '2025-03-31 23:59:59'` (L7): still passes (A-13). Catchable with one half-second row;
  recommended to leave as chunk 18 decided.
- 0013 empty email (L5, group 3): still passes (A-19), and is now a correct answer, since the
  statement says an email is never empty or only spaces.

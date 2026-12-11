Model: claude-fable-5-2

# Chunk 19 trap hunt, block B (0015–0028)

Run: `npm run -s hunt:traps -- --only 0015,0016,0017,0018,0019,0020,0021,0022,0023,0024,0025,0026,0027,0028`
→ 245 candidates in 14 problems: 197 caught, 48 holes (0 order-only), 0 errors.

Of the 48 that pass: 27 real (1 High, 4 Medium, 22 Low, five of the Lows being the `23:59:59` class), 5 untestable
row-order cases, 5 untestable text-for-date cases, 6 correct equivalents, 5 far-fetched.
Every proposed test below is a **new** file; no existing expected output changes. Each was checked by
copying the problem to the scratchpad, adding the file and re-running the hunt with `--problems`:
the reference and all `alt/` queries still pass, and the candidates named are caught.

## Summary

| Problem | Candidates | Caught | Holes | Errors | Real holes |
|---|---|---|---|---|---|
| 0015 above-average-spend-campaigns | 16 | 8 | 8 | 0 | 7 |
| 0016 daily-active-users-by-platform | 16 | 12 | 4 | 0 | 1 (seed) |
| 0017 monthly-revenue-year-to-date | 20 | 17 | 3 | 0 | 1 |
| 0018 second-order-within-30-days | 20 | 19 | 1 | 0 | 0 |
| 0019 note-sharing-funnel | 18 | 14 | 4 | 0 | 2 (1 seed) |
| 0020 weekly-cohort-retention | 19 | 18 | 1 | 0 | 0 |
| 0021 seven-day-average-of-debits | 19 | 17 | 2 | 0 | 0 |
| 0022 loan-status-at-year-end | 18 | 15 | 3 | 0 | 2 (1 seed) |
| 0023 paid-above-department-average | 15 | 10 | 5 | 0 | 4 |
| 0024 largest-pay-rise | 18 | 12 | 6 | 0 | 1 |
| 0025 median-watch-time-by-genre | 15 | 13 | 2 | 0 | 1 |
| 0026 monthly-plays-by-device | 16 | 14 | 2 | 0 | 1 (seed) |
| 0027 depot-on-time-vs-network | 16 | 11 | 5 | 0 | 5 |
| 0028 rebooked-after-no-show | 19 | 17 | 2 | 0 | 2 |
| **Total** | **245** | **197** | **48** | **0** | **27** |

Candidate files are in `_hunt/<problem>/<name>.sql`.

## Holes, most serious first

### B-1. 0027 `on-time-inner-join`: a depot with nothing on time disappears. real, High

```sql
-- Counts delivered and on-time shipments in two CTEs and inner-joins them: a depot with nothing on time has no on-time row and disappears.
WITH march AS (SELECT * FROM shipments WHERE promised_date BETWEEN DATE '2024-03-01' AND DATE '2024-03-31' AND delivered_at IS NOT NULL),
del AS (SELECT origin_depot_id AS depot_id, COUNT(*) AS delivered FROM march GROUP BY 1),
ont AS (SELECT origin_depot_id AS depot_id, COUNT(*) AS on_time FROM march WHERE delivered_at::date <= promised_date GROUP BY 1),
net AS (SELECT 100.0 * (SELECT COUNT(*) FROM march WHERE delivered_at::date <= promised_date) / NULLIF((SELECT COUNT(*) FROM march), 0) AS pct)
SELECT d.depot_id, d.name AS depot_name, del.delivered, ROUND(100.0 * ont.on_time / del.delivered, 1) AS on_time_pct,
       ROUND(net.pct, 1) AS network_on_time_pct, ROUND(100.0 * ont.on_time / del.delivered - net.pct, 1) AS diff_pp
FROM del JOIN ont USING (depot_id) JOIN depots d USING (depot_id) CROSS JOIN net;
```

Wrong because: "One row per depot with at least one delivered shipment promised for March 2024."
No test has a depot whose on-time count is 0 (the lowest is 1 of 7), so counting on-time shipments
in a separate `WHERE … GROUP BY` and inner-joining passes everything. A common shape for learners
who haven't met `FILTER`/`CASE` counting.

### B-2. 0027 `zero-rate-null`: same shape with a LEFT JOIN and no COALESCE. real, Medium

```sql
-- LEFT JOIN to the on-time counts without COALESCE: a depot with nothing on time shows NULL rates instead of 0.0.
WITH march AS (SELECT * FROM shipments WHERE promised_date BETWEEN DATE '2024-03-01' AND DATE '2024-03-31' AND delivered_at IS NOT NULL),
del AS (SELECT origin_depot_id AS depot_id, COUNT(*) AS delivered FROM march GROUP BY 1),
ont AS (SELECT origin_depot_id AS depot_id, COUNT(*) AS on_time FROM march WHERE delivered_at::date <= promised_date GROUP BY 1),
net AS (SELECT 100.0 * (SELECT COUNT(*) FROM march WHERE delivered_at::date <= promised_date) / NULLIF((SELECT COUNT(*) FROM march), 0) AS pct)
SELECT d.depot_id, d.name AS depot_name, del.delivered, ROUND(100.0 * ont.on_time / del.delivered, 1) AS on_time_pct,
       ROUND(net.pct, 1) AS network_on_time_pct, ROUND(100.0 * ont.on_time / del.delivered - net.pct, 1) AS diff_pp
FROM del LEFT JOIN ont USING (depot_id) JOIN depots d USING (depot_id) CROSS JOIN net;
```

Wrong because: the depot's rate is "its on-time shipments as a percentage of its delivered
shipments", which is 0.0, not NULL. Same missing data as B-1.

Fix for B-1, B-2 (also catches B-14 and the 0027 part of B-19):

New hidden test `tests/11-nothing-on-time.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO depots VALUES
    (1, 'Northgate'),
    (2, 'Harbourside'),
    (3, 'Northgate');
INSERT INTO shipments VALUES
    (52000, 1, '2024-03-04', '2024-03-05 09:00:00'),
    (52001, 1, '2024-03-11', '2024-03-13 10:30:00'),
    (52002, 2, '2024-03-06', '2024-03-06 23:59:59.5'),
    (52003, 2, '2024-03-12', '2024-03-12 08:15:00'),
    (52004, 2, '2024-03-19', '2024-03-21 14:00:00'),
    (52005, 3, '2024-03-07', '2024-03-07 11:00:00');
```

Reference: `(1, Northgate, 2, 0.0, 50.0, -50.0)`, `(2, Harbourside, 3, 66.7, 50.0, 16.7)`,
`(3, Northgate, 1, 100.0, 50.0, 50.0)`. B-1 drops depot 1; B-2 returns NULL for its rate and gap.
(If the same-name depot and the half-second row are not wanted, name depot 3 differently and use
`23:59:59`; B-1 and B-2 are still caught.)

### B-3. 0024 `tie-by-record-id`: exact ties broken by the lower `record_id`. real, Medium

```sql
-- Breaks exact ties by the lower record_id, not the earlier date.
WITH changes AS (
    SELECT record_id, employee_id, effective_on,
           LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_salary,
           LAG(effective_on) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_on,
           FIRST_VALUE(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS first_salary,
           salary AS new_salary
    FROM salary_history
),
rises AS (
    SELECT record_id, employee_id, effective_on, previous_on, previous_salary, new_salary, (new_salary - previous_salary) * 100.0 / previous_salary AS pct
    FROM changes
    WHERE new_salary > previous_salary
),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY pct DESC, record_id) AS rn FROM rises
)
SELECT employee_id, effective_on AS effective_on, previous_salary, new_salary, ROUND(pct, 2) AS rise_pct
FROM ranked WHERE rn = 1;
```

Wrong because: "if two rises tie exactly, return the earlier" and "`record_id` is no guide to that
order: some history was back-filled later, with higher ids." Tests 02 and 09 back-fill records but
never inside an exact tie; test 03's ties have ids in date order.

New hidden test `tests/11-tied-rises-back-filled.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO salary_history VALUES
    (1, 51, '2016-01-04', 40000),
    (2, 51, '2022-04-01', 48400),
    (3, 51, '2019-04-01', 44000);
```

Reference: `(51, 2019-04-01, 40000, 44000, 10.00)`. Candidate: `(51, 2022-04-01, 44000, 48400, 10.00)`.

### B-4. 0028 `min-time-joined-back-min-id`: a cancelled appointment in the rebooking's slot wins. real, Medium

```sql
-- Joins back on the earliest time and takes MIN(id), but forgets the not-cancelled test on the way back: a cancelled appointment in the same slot can win.
WITH firsts AS (SELECT m.appointment_id, m.patient_id, m.provider_id, m.scheduled_at, MIN(f.scheduled_at) AS t
  FROM appointments m JOIN appointments f ON f.patient_id = m.patient_id AND f.provider_id = m.provider_id AND f.status <> 'cancelled'
   AND f.scheduled_at > m.scheduled_at AND f.scheduled_at::date <= m.scheduled_at::date + 14
  WHERE m.status = 'no_show' GROUP BY 1, 2, 3, 4)
SELECT x.appointment_id AS missed_appointment_id, x.patient_id, x.provider_id, MIN(f.appointment_id) AS rebooked_appointment_id, x.t::date - x.scheduled_at::date AS days_later
FROM firsts x JOIN appointments f ON f.patient_id = x.patient_id AND f.provider_id = x.provider_id AND f.scheduled_at = x.t
GROUP BY 1, 2, 3, x.t, x.scheduled_at;
```

Wrong because: the rebooking "is not `cancelled`". Finding the earliest valid time and joining
back on the time alone (a common pattern) forgets the status on the way back. No test has a
cancelled appointment sharing a slot with a valid one.

Fix (the second patient also catches B-10):

New hidden test `tests/12-cancelled-in-the-same-slot.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO appointments VALUES
    (7000, 1901, 100, 'no_show',   '2024-11-04 09:00:00'),
    (7001, 1901, 100, 'cancelled', '2024-11-07 10:00:00'),
    (7002, 1901, 100, 'completed', '2024-11-07 10:00:00'),
    (7010, 1902, 101, 'no_show',   '2024-11-04 09:00:00'),
    (7012, 1902, 101, 'completed', '2024-11-06 09:00:00'),
    (7011, 1902, 101, 'completed', '2024-11-06 15:00:00');
```

Reference: `(7000, 1901, 100, 7002, 3)`, `(7010, 1902, 101, 7012, 2)`. B-4 returns 7001 for the
first; B-10 returns 7011 for the second.

### B-5. 0023 `filter-on-rounded-above-by`: filters on the rounded gap. real, Medium

```sql
-- Filters on the rounded above_by being positive: someone under half a penny above is missed.
WITH current_staff AS (
    SELECT employee_id, full_name, department_id, salary,
           AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
    FROM employees
    WHERE left_on IS NULL AND department_id IS NOT NULL
)
SELECT d.department_id, d.name AS department_name, c.employee_id, c.full_name, c.salary,
       ROUND(c.dept_avg, 2) AS department_avg,
       ROUND(c.salary - c.dept_avg, 2) AS above_by
FROM current_staff c
JOIN departments d ON d.department_id = c.department_id
WHERE ROUND(c.salary - c.dept_avg, 2) > 0;
```

Wrong because: "strictly greater than that average, compared with the exact average before any
rounding." Someone under half a penny above the average has `above_by` 0.00 and is dropped. Test 09
has a gap of exactly 0.005 (rounds up to 0.01), never one below it.

Fix for B-5, B-7 and B-13 in one file:

New hidden test `tests/10-fractions-and-future-leavers.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO departments VALUES
    (10, 'Finance',    'Leeds'),
    (20, 'Legal',      'Leeds'),
    (30, 'Operations', 'Glasgow');
INSERT INTO employees VALUES
    (1, 'Imre Vasko',    10, 50000.00, NULL),
    (2, 'Lotte Brandt',  10, 50000.50, NULL),
    (3, 'Kwame Adjei',   10, 50001.00, NULL),
    (4, 'Sunniva Holm',  20, 40000.00, NULL),
    (5, 'Tobias Reyes',  20, 40000.01, NULL),
    (6, 'Anwen Pryce',   20, 40000.01, NULL),
    (7, 'Polly Eklund',  30, 30000.00, NULL),
    (8, 'Bashir Rahimi', 30, 32000.00, NULL),
    (9, 'Nell Castell',  30, 90000.00, '2099-12-31');
```

Reference: `(10, Finance, 3, Kwame Adjei, 50001.00, 50000.50, 0.50)`,
`(20, Legal, 5, Tobias Reyes, 40000.01, 40000.01, 0.00)`, `(20, Legal, 6, Anwen Pryce, 40000.01, 40000.01, 0.00)`,
`(30, Operations, 8, Bashir Rahimi, 32000.00, 31000.00, 1000.00)`.
B-5 drops both Legal rows. Note the reference's own Legal rows show `above_by` 0.00 for people who
are above the average; that follows from the statement, but if it looks odd, drop department 20 and
B-5 stays open.

### B-6. 0015 `avg-rounded-whole`, `avg-floor`: average rounded or floored to a whole number. real, Low (2 holes)

```sql
-- Rounds the average to a whole number before comparing.
SELECT campaign_id, name, spend FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01' AND spend > (SELECT ROUND(AVG(spend)) FROM campaigns WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
```

`avg-floor` is the same with `FLOOR(AVG(spend))`. Wrong because the comparison is with the average
itself; test 08 (average 1000.005) only separates rounding to 2 places and rounding up.

New hidden test `tests/09-fractional-average.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO campaigns VALUES
    (1, 'Seed tray bundle', 'email',  '2025-03-03', 1000.20),
    (2, 'Compost week',     'search', '2025-03-17', 1000.60),
    (3, 'Bulb planting',    'video',  '2025-04-07', 1001.00);
```

Average 1000.60. Reference: `(3, Bulb planting, 1001.00)`. `ROUND` gives 1001 and returns nothing;
`FLOOR` gives 1000 and returns all three.

### B-7. 0023 `compare-round-whole-average`, `compare-floor-average`: same mistake on the department average. real, Low (2 holes)

```sql
-- Compares with the average rounded to a whole unit.
WITH a AS (SELECT department_id, AVG(salary) AS avg_salary FROM employees WHERE left_on IS NULL AND department_id IS NOT NULL GROUP BY department_id)
SELECT d.department_id, d.name AS department_name, e.employee_id, e.full_name, e.salary, ROUND(a.avg_salary, 2) AS department_avg, ROUND(e.salary - a.avg_salary, 2) AS above_by
FROM employees e JOIN a ON a.department_id = e.department_id JOIN departments d ON d.department_id = e.department_id
WHERE e.left_on IS NULL AND e.salary > ROUND(a.avg_salary);
```

`compare-floor-average` uses `c.salary > FLOOR(c.dept_avg)`. Fix: department 10 in the B-5 test
(average 50000.50): rounding drops Kwame Adjei, flooring adds Lotte Brandt.

### B-8. 0015 `window-then-year-filter`, `inner-open-ended`, `inner-upper-inclusive`: the average reaches past 2025. real, Low (3 holes)

```sql
-- Window average computed over all campaigns from 2025 on, year filter applied after.
SELECT campaign_id, name, spend FROM (
  SELECT campaign_id, name, spend, start_date, AVG(spend) OVER () AS a FROM campaigns WHERE start_date >= DATE '2025-01-01'
) t WHERE start_date < DATE '2026-01-01' AND spend > a
ORDER BY spend DESC, campaign_id;
```
```sql
-- The average covers 2025 onwards (no upper bound), the outer filter is right.
SELECT campaign_id, name, spend FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01' AND spend > (SELECT AVG(spend) FROM campaigns WHERE start_date >= DATE '2025-01-01')
ORDER BY spend DESC, campaign_id;
```

`inner-upper-inclusive` (chunk 18's surviving mutant) has `start_date <= DATE '2026-01-01'` in the
subquery only. Wrong because "The **average** is the mean `spend` of the 2025 campaigns". The
existing trap `average-of-all-years` is caught only through 2024 rows; the 2026 rows in tests 01, 03
and 07 are too close to the 2025 average to change the result. Chunk 18 judged the one-sided
mutant not learner-like; the window form above is one coherent query, and the fix is one cheap test.

Fix (also carries the tie for B-9):

New hidden test `tests/10-later-years-and-ties.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO campaigns VALUES
    (1, 'Zinnia seed week',  'email',   '2025-02-03',  3000.00),
    (2, 'Aster plug plants', 'search',  '2025-05-12',  3000.00),
    (3, 'Lawn feed guide',   'video',   '2025-06-16',  1000.00),
    (4, 'Patio pots sale',   'display', '2025-09-01',  1000.00),
    (5, 'New year launch',   'display', '2026-01-01', 60000.00),
    (6, 'Spring TV spot',    'video',   '2026-03-09', 90000.00);
```

2025 average 2000. Reference: `(1, Zinnia seed week, 3000.00)`, `(2, Aster plug plants, 3000.00)`.
All three B-8 candidates return nothing (average 13600 or more).

### B-9. 0015 `order-tie-by-name`: equal spend ordered by name. real, Low

```sql
-- Breaks spend ties by name instead of campaign_id.
SELECT campaign_id, name, spend FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01' AND spend > (SELECT AVG(spend) FROM campaigns WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, name;
```

Wrong because: "Order by `spend`, highest first, then by `campaign_id`, lowest first." In test 05
the tied pair (23 Herb kit launch, 24 Summer sale) sorts the same by name and by id. Fix: the B-8
test, where id order (1, 2) and name order (Aster, Zinnia) disagree.

### B-10. 0028 `order-by-date-then-id`: first follow-up by date, then id. real, Low

```sql
-- First follow-up by calendar date then id: two slots on one day go by id, not time.
WITH follow_ups AS (
    SELECT m.appointment_id AS missed_appointment_id, m.patient_id, m.provider_id,
           f.appointment_id AS rebooked_appointment_id,
           f.scheduled_at::date - m.scheduled_at::date AS days_later,
           ROW_NUMBER() OVER (PARTITION BY m.appointment_id ORDER BY f.scheduled_at::date, f.appointment_id) AS rn
    FROM appointments m
    JOIN appointments f
      ON f.patient_id = m.patient_id AND f.provider_id = m.provider_id
     AND f.status <> 'cancelled' AND f.scheduled_at > m.scheduled_at AND f.scheduled_at::date <= m.scheduled_at::date + 14
    WHERE m.status = 'no_show'
)
SELECT missed_appointment_id, patient_id, provider_id, rebooked_appointment_id, days_later
FROM follow_ups WHERE rn = 1;
```

Wrong because: "The first is the one with the earliest `scheduled_at`, then the lower
`appointment_id` on a tie." No test has two follow-ups on one day at different times with the ids
the other way round. Fix: patient 1902 in the B-4 test.

### B-11. 0022 `day-then-id`: latest change by day, then id. real, Low

```sql
-- Orders by the calendar day and then change_id: two changes on one day at different times go by id, not time.
WITH ranked AS (
    SELECT loan_id, status, changed_at,
           ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at::date DESC, change_id DESC) AS rn
    FROM loan_status_changes
    WHERE changed_at < '2025-01-01'
)
SELECT loan_id, status, changed_at AS status_since
FROM ranked WHERE rn = 1;
```

Wrong because the higher `change_id` decides only "when two changes for a loan have exactly the
same `changed_at`". No hand-written test has two changes on one day at different times with ids
reversed, and the generated one doesn't happen to.

New hidden test `tests/10-same-day-different-times.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO loan_status_changes VALUES
    (91001, 371, 'active',     '2024-03-01 09:00:00'),
    (91003, 371, 'in_arrears', '2024-11-05 02:00:00'),
    (91002, 371, 'active',     '2024-11-05 15:00:00'),
    (91004, 372, 'active',     '2024-06-10 10:00:00'),
    (91005, 372, 'repaid',     '2024-12-31 23:59:59.5');
```

Reference: `(371, active, 2024-11-05 15:00:00)`, `(372, repaid, 2024-12-31 23:59:59.5)`.
Candidate: `(371, in_arrears, 2024-11-05 02:00:00)`. Loan 372 is the fractional-second row for
B-19; leave it out if that seed is skipped.

### B-12. 0019 `zero-share-rate-null`: share rate NULL when nobody shared. real, Low

```sql
-- Share rate is NULL when nobody shared (NULLIF on the numerator too).
WITH cohort AS (
    SELECT user_id FROM users WHERE signed_up_at >= '2024-03-01' AND signed_up_at < '2024-04-01'
),
per_user AS (
    SELECT c.user_id,
           MIN(CASE WHEN e.event_type = 'note_create' THEN e.occurred_at END) AS first_create,
           MAX(CASE WHEN e.event_type = 'note_share' THEN e.occurred_at END) AS last_share
    FROM cohort c LEFT JOIN events e ON e.user_id = c.user_id 
    GROUP BY c.user_id
),
steps AS (
    SELECT COUNT(*) AS signed_up, COUNT(first_create) AS created_note,
           COUNT(CASE WHEN last_share > first_create THEN 1 END) AS shared_note
    FROM per_user
)
SELECT signed_up, created_note, shared_note,
       ROUND(100.0 * created_note / NULLIF(signed_up, 0), 1) AS create_rate_pct,
       ROUND(100.0 * NULLIF(shared_note, 0) / NULLIF(created_note, 0), 1) AS share_rate_pct
FROM steps;
```

Wrong because only "a percentage whose base is 0 is blank (NULL)"; with 2 note writers and 0
sharers the rate is 0.0. Test 06 checks this for the create rate; no test has `created_note > 0`
with `shared_note = 0`.

New hidden test `tests/11-nobody-shared.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO users VALUES
    (91, '2024-03-04 10:00:00'),
    (92, '2024-03-12 13:30:00'),
    (93, '2024-03-31 23:59:59.5');
INSERT INTO events VALUES
    (901, 91, 'note_create', '2024-03-04 10:05:00'),
    (902, 92, 'note_create', '2024-03-13 09:00:00'),
    (903, 92, 'note_share',  '2024-03-12 14:00:00');
```

Reference: `3, 2, 0, 66.7, 0.0`. Candidate: `3, 2, 0, 66.7, NULL`. User 93 is the
fractional-second row for B-19 (use `23:59:59` if that seed is skipped: reference unchanged).

### B-13. 0023 `future-leavers-current`: a future `left_on` counted as still here. real, Low

```sql
-- Treats people with a leaving date in the future as still here.
WITH current_staff AS (
    SELECT employee_id, full_name, department_id, salary,
           AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
    FROM employees
    WHERE (left_on IS NULL OR left_on > CURRENT_DATE) AND department_id IS NOT NULL
)
SELECT d.department_id, d.name AS department_name, c.employee_id, c.full_name, c.salary,
       ROUND(c.dept_avg, 2) AS department_avg,
       ROUND(c.salary - c.dept_avg, 2) AS above_by
FROM current_staff c
JOIN departments d ON d.department_id = c.department_id
WHERE c.salary > c.dept_avg;
```

Wrong because "a person **still works here** when `left_on` is NULL". Every `left_on` in the tests
is in the past. Fix: department 30 in the B-5 test (a 90,000 leaver dated 2099-12-31): the
candidate returns Nell Castell instead of Bashir Rahimi. Alternative with no test: say in the
statement that `left_on` is never in the future.

### B-14. 0027 `grouped-by-name`: depots grouped by name. real, Low

```sql
-- Groups by the depot name: two depots sharing a name would be merged.
WITH p AS (SELECT d.name, MIN(d.depot_id) AS depot_id, COUNT(*) AS delivered, COUNT(*) FILTER (WHERE s.delivered_at::date <= s.promised_date) AS on_time
  FROM shipments s JOIN depots d ON d.depot_id = s.origin_depot_id
  WHERE s.promised_date BETWEEN DATE '2024-03-01' AND DATE '2024-03-31' AND s.delivered_at IS NOT NULL GROUP BY d.name)
SELECT depot_id, name AS depot_name, delivered, ROUND(100.0 * on_time / delivered, 1) AS on_time_pct,
       ROUND(100.0 * SUM(on_time) OVER () / SUM(delivered) OVER (), 1) AS network_on_time_pct,
       ROUND(100.0 * on_time / delivered - 100.0 * SUM(on_time) OVER () / SUM(delivered) OVER (), 1) AS diff_pp
FROM p;
```

Wrong because the result is "one row per depot"; nothing says names are unique, and no test repeats
one. Fix: the two Northgates in the B-1 test (the candidate merges them into 1 of 3). Or settle it
by wording: "depot names are unique".

### B-15. 0027 `float-times-ten`: rounding in double precision. real, Low

```sql
-- Rounds in double precision with ROUND(x * 10) / 10 (half-to-even on floats).
WITH per_depot AS (
    SELECT origin_depot_id AS depot_id, COUNT(*) AS delivered,
           COUNT(*) FILTER (WHERE delivered_at::date <= promised_date) AS on_time
    FROM shipments
    WHERE promised_date >= DATE '2024-03-01' AND promised_date < DATE '2024-04-01' AND delivered_at IS NOT NULL
    GROUP BY origin_depot_id
),
network AS (
    SELECT 100 * SUM(on_time)::float8 / SUM(delivered) AS pct FROM per_depot
)
SELECT d.depot_id, d.name AS depot_name, p.delivered,
       ROUND(100 * p.on_time::float8 / p.delivered * 10) / 10 AS on_time_pct,
       ROUND(n.pct * 10) / 10 AS network_on_time_pct,
       ROUND((100 * p.on_time::float8 / p.delivered - n.pct) * 10) / 10 AS diff_pp
FROM per_depot p JOIN depots d ON d.depot_id = p.depot_id CROSS JOIN network n;
```

Wrong because `ROUND` on a double rounds halves to even, so 6.25 becomes 6.2, not 6.3. 0025 already
has a test for this trick (02, the half-hundredth median); 0027 has no rate ending in exactly 5 at
the second decimal.

New hidden test `tests/12-one-in-sixteen.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO depots VALUES
    (4, 'Millbrook');
INSERT INTO shipments
SELECT 53000 + g, 4, DATE '2024-03-04', CASE WHEN g = 1 THEN TIMESTAMP '2024-03-04 10:00:00' ELSE TIMESTAMP '2024-03-06 10:00:00' END
FROM generate_series(1, 16) AS g;
```

(Write the 16 rows out as literals if tests must be plain `VALUES`.) Reference:
`(4, Millbrook, 16, 6.3, 6.3, 0.0)`. Candidate: 6.2 and 6.2.

### B-16. 0025 `distinct-play-rows`: identical repeat plays collapsed. real, Low

```sql
-- De-duplicates identical (viewer, title, duration) plays first.
SELECT t.genre, COUNT(*) AS plays,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2) AS median_minutes,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2) AS p90_minutes
FROM (SELECT DISTINCT viewer_id, title_id, seconds_watched FROM plays) p JOIN titles t ON t.title_id = p.title_id
WHERE p.seconds_watched IS NOT NULL
GROUP BY t.genre ;
```

Wrong because "every play counts on its own, even repeat plays by one viewer". No test has one
viewer playing one title twice for exactly the same number of seconds.

New hidden test `tests/09-identical-repeat-plays.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO titles VALUES
    (600, 'Lantern Row', 'drama');

INSERT INTO plays VALUES
    (1, 1, 600, 1200),
    (2, 1, 600, 1200),
    (3, 2, 600, 3000);
```

Reference: `drama, 3, 20.00, 44.00`. Candidate: `drama, 2, 35.00, 47.00`.

### B-17. 0017 `sum-distinct`: `SUM(DISTINCT amount)`. real, Low

```sql
-- SUM(DISTINCT amount): two orders of the same amount in a month count once.
WITH monthly AS (
    SELECT date_trunc('month', ordered_at) AS month, SUM(DISTINCT amount) AS revenue
    FROM orders WHERE status = 'delivered' GROUP BY 1
),
calendar AS (
    SELECT generate_series(MIN(month), MAX(month), interval '1 month') AS month FROM monthly
),
filled AS (
    SELECT c.month, COALESCE(m.revenue, 0) AS revenue
    FROM calendar c LEFT JOIN monthly m ON m.month = c.month
)
SELECT month::date AS month, revenue,
       SUM(revenue) OVER (PARTITION BY date_trunc('year', month) ORDER BY month) AS ytd_revenue,
       revenue - LAG(revenue) OVER (ORDER BY month) AS change_from_prev_month
FROM filled ORDER BY month;
```

Wrong because revenue is "the total `amount` of orders". No month in any test has two delivered
orders of the same amount (the generated test included).

New hidden test `tests/09-equal-amounts.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO orders VALUES
    (1000, 'delivered', 50.00, '2025-03-03 10:00:00'),
    (1001, 'delivered', 50.00, '2025-03-17 15:30:00'),
    (1002, 'delivered', 50.00, '2025-04-02 09:00:00'),
    (1003, 'delivered', 20.00, '2025-04-20 12:00:00');
```

Reference: `(2025-03-01, 100.00, 100.00, NULL)`, `(2025-04-01, 70.00, 170.00, -30.00)`.
Candidate: `(…, 50.00, 50.00, NULL)`, `(…, 70.00, 120.00, 20.00)`.

### B-18. 0015 `avg-distinct`: `AVG(DISTINCT spend)`. real, Low

```sql
-- AVG(DISTINCT spend): two campaigns with the same spend count once in the average.
SELECT campaign_id, name, spend FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01' AND spend > (SELECT AVG(DISTINCT spend) FROM campaigns WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
```

Wrong because the average is over campaigns, not distinct amounts. Test 05's duplicate (4,200
twice) doesn't move the average across any spend.

New hidden test `tests/11-repeated-spend.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO campaigns VALUES
    (1, 'Seed swap newsletter', 'email',  '2025-01-13', 100.00),
    (2, 'Spring bulbs',         'email',  '2025-02-17', 100.00),
    (3, 'Herb kit launch',      'email',  '2025-03-21', 100.00),
    (4, 'Summer sale',          'email',  '2025-04-07', 100.00),
    (5, 'Autumn bulbs',         'search', '2025-08-08', 220.00),
    (6, 'Holiday wreaths',      'social', '2025-11-24', 500.00);
```

Average 186.67. Reference: `(6, Holiday wreaths, 500.00)`, `(5, Autumn bulbs, 220.00)`. Candidate
(average 273.33): campaign 6 only.

### B-19. `<= 23:59:59` period ends (group 5 seeds, plus 0027). real, Low (5 holes)

- 0016 `end-235959`: `occurred_at <= '2024-06-16 23:59:59'`
- 0019 `end-235959`: `signed_up_at <= '2024-03-31 23:59:59'`
- 0022 `end-235959`: `changed_at <= '2024-12-31 23:59:59'`
- 0026 `end-235959`: `p.started_at BETWEEN m.month AND m.month + interval '1 month' - interval '1 second'`
- 0027 `end-of-day-235959`: `delivered_at <= promised_date + TIME '23:59:59'` (not a seed, same class)

Wrong by each statement's "up to, but not including" (0027: "at any time of day"), but only on a
timestamp with a fraction of a second, which no test has. Chunk 18 recommended no test (L7). The
tests are one row each if wanted: 0019, 0022 and 0027 rows are already in the B-12, B-11 and B-1
tests above; for 0016 and 0026:

New hidden test `0016 tests/09-fraction-of-a-second.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO events VALUES
    (901, 1, 'web', '2024-06-16 23:59:59.5'),
    (902, 2, 'ios', '2024-06-12 10:00:00');
```

New hidden test `0026 tests/09-fraction-of-a-second.sql` (rows verified in a scratch copy of the problem: reference and every alt pass, the candidate fails):

```sql
INSERT INTO plays VALUES
    (200, 1, 'tv',  '2025-01-31 23:59:59.5'),
    (201, 2, 'web', '2025-03-10 12:00:00');
```

0016 reference: `(2024-06-12, ios, 1)`, `(2024-06-16, web, 1)`; the candidate loses the second row.
0026 reference: January `1, 0, 0, 0, 1`, March `0, 0, 0, 1, 1`, other months 0; the candidate has
January all 0. Still my recommendation: skip unless the sample data is meant to show fractional
seconds; a learner who writes this is never wrong on whole-second data.

### B-20. Missing or partial `ORDER BY` that Postgres happens to satisfy. untestable (5 holes)

- 0016 `no-order-by`, `order-date-only`: `COUNT(DISTINCT …)` with `GROUP BY date, platform` runs as
  a sorted group aggregate, so rows come out in date, platform order with rows loaded either way.
- 0017 `no-final-order-by`, 0021 `no-order-by`: the last window sort is by month / day.
- 0024 `no-tie-break` (`ROW_NUMBER() … ORDER BY pct DESC` with no `effective_on`): rows reach the
  ranking already in `effective_on` order from the `LAG` sort, and the sort keeps that order for
  equal percentages. The B-3 test doesn't catch it either.

No data catches these (hunt verdict is HOLE, not ORDER: reversed loading changes nothing).
Suggested *Common mistakes* line for 0016, 0017, 0021: "The rows come out in order even without the
final `ORDER BY` here, because of how Postgres happens to run the query. That is luck, not a
guarantee: always sort explicitly." For 0024: "Without `effective_on` in the ranking's `ORDER BY`,
which of two tied rises comes first is up to the database."

### B-21. Dates and timestamps returned as text. untestable (5 holes)

0016 `date-as-text`, 0017 `month-as-text`, 0020 `week-as-text`, 0022 `since-as-text`, 0026
`month-as-text` (`to_char(…, 'YYYY-MM-DD')` or `::text`). The statements say "a date"; the
comparator compares rendered values, so text that looks the same is the same (a timestamp at
midnight is caught everywhere it was tried). Nothing to do in the data; no explanation line needed.

### B-22. Correct equivalents. correct (6 holes), none worth an `alt/`

- 0015 `avg-as-float`, 0019 `float-round`, 0023 `float-average`, 0024 `float-ratio`: the same
  arithmetic in double precision, cast back to numeric before rounding. Results match on every test
  including the half-penny ones; float error cannot change a verdict on these sizes.
- 0018 `order-by-date-desc-id` (`ORDER BY ordered_at::date, order_id DESC`): only dates are
  returned, so the order within a date cannot matter.
- 0021 `calendar-from-feb-22`: an extra lead-in day is harmless with a `ROWS` frame.

### B-23. Far-fetched. skip (5 holes)

- 0019 `share-a-minute-later` (share at least a minute after the first note): no test has a share
  1–59 seconds after the note, but nobody would write it.
- 0024 `lag-by-year` (history ordered by `EXTRACT(YEAR …)`), `rank-on-4dp` (ranking on the
  percentage rounded to 4 places; test 10's near-tie differs at the third), `real-pct` (percentage
  cast to `real`).
- 0025 `numeric-truncated-cast` (percentile cast to `numeric(10,1)` seconds before dividing).

## Problems with no real hole

- 0018: clean in substance: 20 candidates, 19 caught; the one that passes is a correct equivalent (B-22). Note `order-by-order-id` (numbering by `order_id`) is caught only by the generated test 09.
- 0020: clean in substance: 19 candidates, 18 caught; the one that passes is text-for-date (B-21).
- 0021: clean in substance: 19 candidates, 17 caught; the two that pass are a correct equivalent (B-22) and the untestable missing `ORDER BY` (B-20).

Thin coverage worth knowing (caught, but by one test only): 0019 `by-event-id` (later judged by
`event_id`) only by test 10; 0019 `after-last-note` and `any-note-event` only by the generated test 09;
0028 `lead-next-appointment` only by test 11.

## Group 5 seeds re-run

- 0016 `<= '2024-06-16 23:59:59'`: still passes (HOLE). B-19.
- 0019 `<= '2024-03-31 23:59:59'`: still passes (HOLE). B-19.
- 0022 `<= '2024-12-31 23:59:59'`: still passes (HOLE). B-19.
- 0026 month end at `23:59:59`: still passes (HOLE). B-19.
- 0021 (A-L1, drops debits with no `account_id`): already a trap (`traps/drops-unmatched-debits.sql`, caught by test 09); not re-submitted.
- 0015 chunk-18 mutant (`<= '2026-01-01'` in the average only): still passes (HOLE). B-8.
- 0006, 0051 and the other group 5 items are outside block B.

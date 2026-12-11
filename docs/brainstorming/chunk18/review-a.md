# Chunk 18, review A: problems 0001 to 0054

Hostile review of the rewritten statements against the hidden tests. Written 2026-12-11.

## Summary

- **54 problems reviewed** (0001 to 0054). Every statement and worked example was read against the
  schema, the reference, the test notes and the traps; the worked examples' arithmetic was
  re-done by hand (all correct).
- **How it was checked.** About 80 hand-written probes (wrong answers as traps, other correct
  answers as alts) and a mutation sweep: about 330 one-change copies of the 54 reference
  solutions (`>=` to `>`, `<` to `<=`, `DESC` to `ASC`, dropped `DISTINCT`, `LEFT JOIN` to
  `JOIN`, `UNION ALL` to `UNION`, `MIN`/`MAX` swapped, `RANK`/`DENSE_RANK`/`ROW_NUMBER` swapped,
  each number plus one, each `AND` line removed, each tie-break flipped). All were run through
  `npm run build:problems -- --problems _w18-a --check --matrix`. Every mutant that survived was
  read; all but the ones listed below give the same answer as the reference on any legal data
  (three half-mutants are noted at the end of "Probes that were caught").
- **Findings: 18.** By kind: wrong answer accepted 11, two readings 4, wording only 2, build 1,
  correct answer rejected 0. By severity: **High 4, Medium 6, Low 8.**
- **No correct answer was rejected.** Float arithmetic cast to numeric before rounding passed in
  0012, 0020, 0021, 0024 and 0052; numeric division passed in 0025. Every `ordered: true`
  statement gives a total order.
- **Every High and Medium fix below was tried in the scratch copy**: with the new test file
  added, the reference and all alts still pass and the trap fails. The scratch copies (new test
  plus `traps/zz-*.sql`) are in `_w18-a/` for 0015, 0016, 0019, 0021, 0022, 0023, 0024, 0027,
  0028 and 0044. None of the High or Medium fixes changes the expected output of an existing
  test: they are new test files, plus one wording change (M4). The Low fixes are wording changes
  (L1, L3, L5), one new test (L1) and two optional data edits (L2, L4).

The pattern behind most findings: the hand-written tests pin the main boundary of each rule, but
not (a) the same month or week in another year, (b) two things at exactly the same moment, and
(c) an exact value that differs from its rounded form.

## Findings

### High

#### H1. 0019 Note-sharing funnel: a share at the same moment as the first note is accepted

Kind: wrong answer accepted.

The statement says step 3 needs a share "strictly later than their first `note_create`". No test
has a share at exactly the same time as the first note, so `>=` passes every test.

Evidence (trap, `_w18-a/0019-note-sharing-funnel/traps/zz-share-at-same-moment.sql`):

```sql
-- Uses >= : a share at the very moment of the first note counts.
WITH cohort AS (
    SELECT user_id FROM users
    WHERE signed_up_at >= '2024-03-01' AND signed_up_at < '2024-04-01'
),
per_user AS (
    SELECT c.user_id,
           MIN(CASE WHEN e.event_type = 'note_create' THEN e.occurred_at END) AS first_create,
           MAX(CASE WHEN e.event_type = 'note_share'  THEN e.occurred_at END) AS last_share
    FROM cohort c LEFT JOIN events e ON e.user_id = c.user_id
    GROUP BY c.user_id
),
steps AS (
    SELECT COUNT(*) AS signed_up, COUNT(first_create) AS created_note,
           COUNT(CASE WHEN last_share >= first_create THEN 1 END) AS shared_note
    FROM per_user
)
SELECT signed_up, created_note, shared_note,
       ROUND(100.0 * created_note / NULLIF(signed_up, 0), 1)   AS create_rate_pct,
       ROUND(100.0 * shared_note / NULLIF(created_note, 0), 1) AS share_rate_pct
FROM steps;
```

Build line: `✗ _w18-a/0019-note-sharing-funnel/traps/zz-share-at-same-moment.sql: passes every test.`

Proposed fix: new hidden test (also fixes H2). Expected output of existing tests unchanged.

```sql
-- name: Same moment, and other years
-- checks: A share at exactly the same moment as the first note is not strictly later, so it doesn't reach step 3; signups in March 2023 and March 2025 are not in the cohort.
INSERT INTO users VALUES
    (61, '2024-03-10 09:00:00'),
    (62, '2024-03-11 14:20:00'),
    (63, '2023-03-15 08:00:00'),
    (64, '2025-03-02 19:45:00');
INSERT INTO events VALUES
    (601, 61, 'note_create', '2024-03-10 10:00:00'),
    (602, 61, 'note_share',  '2024-03-10 10:00:00'),
    (603, 62, 'note_create', '2024-03-11 15:00:00'),
    (604, 62, 'note_share',  '2024-03-11 15:01:00'),
    (605, 63, 'note_create', '2023-03-15 08:30:00'),
    (606, 63, 'note_share',  '2023-03-16 08:30:00'),
    (607, 64, 'note_create', '2025-03-02 20:00:00');
```

With it: `zz-share-at-same-moment fails 10-same-moment-and-other-years`.

#### H2. 0019 Note-sharing funnel: "March of any year" is accepted

Kind: wrong answer accepted.

The cohort is March 2024, but every signup in the tests is in 2024. A filter on the month number
alone passes.

Evidence (trap, `zz-any-year.sql`):

```sql
-- Checks only the month number of the signup, any year.
WITH cohort AS (
    SELECT user_id
    FROM users
    WHERE EXTRACT(MONTH FROM signed_up_at) = 3
),
per_user AS (
    SELECT c.user_id,
           MIN(CASE WHEN e.event_type = 'note_create' THEN e.occurred_at END) AS first_create,
           MAX(CASE WHEN e.event_type = 'note_share'  THEN e.occurred_at END) AS last_share
    FROM cohort c
    LEFT JOIN events e ON e.user_id = c.user_id
    GROUP BY c.user_id
),
steps AS (
    SELECT COUNT(*)                                          AS signed_up,
           COUNT(first_create)                               AS created_note,
           COUNT(CASE WHEN last_share > first_create THEN 1 END) AS shared_note
    FROM per_user
)
SELECT signed_up,
       created_note,
       shared_note,
       ROUND(100.0 * created_note / NULLIF(signed_up, 0), 1)   AS create_rate_pct,
       ROUND(100.0 * shared_note / NULLIF(created_note, 0), 1) AS share_rate_pct
FROM steps;
```

Build line: `✗ _w18-a/0019-note-sharing-funnel/traps/zz-any-year.sql: passes every test.`

Proposed fix: the test in H1 (users 63 and 64 signed up in March 2023 and March 2025). With it:
`zz-any-year fails 10-same-moment-and-other-years`.

#### H3. 0027 Depot on-time vs network: "March of any year" is accepted

Kind: wrong answer accepted.

Same hole. No test has a promised date in March of another year. 0006 and 0026 already have this
trap; 0027 does not.

Evidence (trap, `zz-any-year.sql`):

```sql
-- Checks only the month number of the promised date, any year.
WITH per_depot AS (
    SELECT origin_depot_id AS depot_id,
           COUNT(*) AS delivered,
           COUNT(*) FILTER (WHERE delivered_at::date <= promised_date) AS on_time
    FROM shipments
    WHERE EXTRACT(MONTH FROM promised_date) = 3
      AND delivered_at IS NOT NULL
    GROUP BY origin_depot_id
),
network AS (
    SELECT 100.0 * SUM(on_time) / SUM(delivered) AS pct
    FROM per_depot
)
SELECT d.depot_id,
       d.name AS depot_name,
       p.delivered,
       ROUND(100.0 * p.on_time / p.delivered, 1) AS on_time_pct,
       ROUND(n.pct, 1) AS network_on_time_pct,
       ROUND(100.0 * p.on_time / p.delivered - n.pct, 1) AS diff_pp
FROM per_depot p
JOIN depots d ON d.depot_id = p.depot_id
CROSS JOIN network n;
```

Build line: `✗ _w18-a/0027-depot-on-time-vs-network/traps/zz-any-year.sql: passes every test.`

Proposed fix: new hidden test. Expected output of existing tests unchanged.

```sql
-- name: March of other years
-- checks: Promises for March 2023 and March 2025 are not March 2024, whenever they were delivered.
INSERT INTO depots VALUES
    (2, 'Harbourside'),
    (6, 'Ashby Cross');
INSERT INTO shipments VALUES
    (51000, 2, '2024-03-04', '2024-03-04 10:00:00'),
    (51001, 2, '2024-03-11', '2024-03-10 16:30:00'),
    (51002, 2, '2024-03-18', '2024-03-20 09:15:00'),
    (51003, 2, '2025-03-05', '2025-03-07 11:00:00'),
    (51004, 6, '2023-03-14', '2023-03-14 13:40:00'),
    (51005, 6, '2023-03-21', '2023-03-21 08:05:00'),
    (51006, 6, '2025-03-10', '2025-03-10 17:20:00');
```

With it: `zz-any-year fails 10-march-of-other-years`.

#### H4. 0044 Back after two weeks: a return on 1 January 2025 is accepted as 2024

Kind: wrong answer accepted.

The usual slip of an inclusive end date (`BETWEEN '2024-01-01' AND '2025-01-01'`, or `<=`) passes:
no test has a return on exactly 1 January 2025. A return on 1 January 2024 is only checked by the
generated test, not by a hand-written one.

Evidence (trap, `zz-incl-2025.sql`):

```sql
-- Includes a return on 1 January 2025.
WITH play_days AS (
    -- One row per player per day, however many sessions they had that day.
    SELECT DISTINCT player_id, started_at::date AS play_day
    FROM sessions
),
gaps AS (
    SELECT player_id, play_day,
           LAG(play_day) OVER (PARTITION BY player_id ORDER BY play_day) AS last_played_on
    FROM play_days
)
SELECT player_id,
       last_played_on,
       play_day                  AS returned_on,
       play_day - last_played_on AS days_away
FROM gaps
WHERE play_day - last_played_on >= 14
  AND play_day >= DATE '2024-01-01'
  AND play_day <= DATE '2025-01-01'
ORDER BY returned_on, player_id;
```

Build line: `✗ _w18-a/0044-back-after-two-weeks/traps/zz-incl-2025.sql: passes every test.`

Proposed fix: new hidden test. Expected output of existing tests unchanged.

```sql
-- name: New Year's Day
-- checks: A return on 1 January 2024 is in 2024; a return on 1 January 2025 is not.
INSERT INTO sessions VALUES
    (51001, 3301, '2023-12-10 19:00:00', '2023-12-10 19:40:00'),
    (51002, 3301, '2024-01-01 10:00:00', '2024-01-01 10:30:00'),
    (51003, 3302, '2024-12-10 20:00:00', '2024-12-10 21:00:00'),
    (51004, 3302, '2025-01-01 00:30:00', '2025-01-01 01:10:00');
```

With it: `zz-incl-2025 fails 10-new-years-day`.

### Medium

#### M1. 0028 Rebooked after a no-show: another appointment at the same moment is accepted as the rebooking

Kind: wrong answer accepted.

The statement says the rebooking's `scheduled_at` is "strictly after the missed one's". A query
that allows the same moment and only rules out the no-show's own row (`>=` plus a different
`appointment_id`) passes. Test 09 has a double booking, but of the follow-up slot, not of the
missed slot.

Evidence (trap, `zz-same-moment-other-appointment.sql`):

```sql
-- Allows a different appointment at the very same moment as the missed one.
WITH follow_ups AS (
    SELECT m.appointment_id AS missed_appointment_id, m.patient_id, m.provider_id,
           f.appointment_id AS rebooked_appointment_id,
           f.scheduled_at::date - m.scheduled_at::date AS days_later,
           ROW_NUMBER() OVER (PARTITION BY m.appointment_id ORDER BY f.scheduled_at, f.appointment_id) AS rn
    FROM appointments m
    JOIN appointments f
      ON f.patient_id = m.patient_id AND f.provider_id = m.provider_id
     AND f.status <> 'cancelled'
     AND f.appointment_id <> m.appointment_id
     AND f.scheduled_at >= m.scheduled_at
     AND f.scheduled_at::date <= m.scheduled_at::date + 14
    WHERE m.status = 'no_show'
)
SELECT missed_appointment_id, patient_id, provider_id, rebooked_appointment_id, days_later
FROM follow_ups WHERE rn = 1;
```

Build line: `✗ _w18-a/0028-rebooked-after-no-show/traps/zz-same-moment-other-appointment.sql: passes every test.`

Proposed fix: new hidden test. Expected output of existing tests unchanged.

```sql
-- name: Another appointment at the same moment
-- checks: A rebooking must be strictly later: another appointment of the same patient and provider at exactly the same moment as the no-show (a double booking, or a second no-show) is not one.
INSERT INTO appointments VALUES
    (6000, 1201, 100, 'no_show',   '2024-10-07 09:00:00'),
    (6001, 1201, 100, 'completed', '2024-10-07 09:00:00'),
    (6002, 1201, 100, 'completed', '2024-10-10 09:00:00'),
    (6003, 1202, 101, 'no_show',   '2024-10-08 14:30:00'),
    (6004, 1202, 101, 'scheduled', '2024-10-08 14:30:00'),
    (6005, 1203, 102, 'no_show',   '2024-10-09 11:00:00'),
    (6006, 1203, 102, 'no_show',   '2024-10-09 11:00:00');
```

With it: `zz-same-moment-other-appointment fails 11-same-moment`.

#### M2. 0023 Paid above department average: the rounded average can be used where the exact one is required

Kind: wrong answer accepted (two traps).

The statement says to compare "with the exact average before any rounding" and to take
`above_by` "from the exact average". Neither is tested: no department average ends in half a
penny, so comparing with the rounded average, or subtracting the rounded average, gives the same
rows.

Evidence (trap 1, `zz-compares-rounded.sql`):

```sql
-- Compares the salary with the rounded average.
WITH current_staff AS (
    SELECT employee_id, full_name, department_id, salary,
           AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
    FROM employees WHERE left_on IS NULL AND department_id IS NOT NULL
)
SELECT d.department_id, d.name AS department_name, c.employee_id, c.full_name, c.salary,
       ROUND(c.dept_avg, 2) AS department_avg,
       ROUND(c.salary - c.dept_avg, 2) AS above_by
FROM current_staff c JOIN departments d ON d.department_id = c.department_id
WHERE c.salary > ROUND(c.dept_avg, 2);
```

Evidence (trap 2, `zz-above-by-from-rounded.sql`):

```sql
-- Subtracts the rounded average.
WITH current_staff AS (
    SELECT employee_id, full_name, department_id, salary,
           AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
    FROM employees WHERE left_on IS NULL AND department_id IS NOT NULL
)
SELECT d.department_id, d.name AS department_name, c.employee_id, c.full_name, c.salary,
       ROUND(c.dept_avg, 2) AS department_avg,
       c.salary - ROUND(c.dept_avg, 2) AS above_by
FROM current_staff c JOIN departments d ON d.department_id = c.department_id
WHERE c.salary > c.dept_avg;
```

Build lines: `✗ …/traps/zz-compares-rounded.sql: passes every test.` and
`✗ …/traps/zz-above-by-from-rounded.sql: passes every test.`

Proposed fix: new hidden test. Expected output of existing tests unchanged.

```sql
-- name: Averages that end in half a penny
-- checks: The comparison and above_by use the exact average: 38,000.01 is above an average of 38,000.005 (shown as 38,000.01), and above_by is rounded after subtracting (999.995 gives 1000.00, not 999.99).
INSERT INTO departments VALUES
    (10, 'Finance', 'Leeds'),
    (20, 'Legal',   'Leeds');
INSERT INTO employees VALUES
    (1, 'Imre Vasko',     10, 40000.00, NULL),
    (2, 'Lotte Brandt',   10, 42000.00, NULL),
    (3, 'Kwame Adjei',    10, 44000.00, NULL),
    (4, 'Sunniva Holm',   10, 46000.02, NULL),
    (5, 'Tobias Reyes',   20, 38000.00, NULL),
    (6, 'Anwen Pryce',    20, 38000.01, NULL);
```

With it: both traps fail `09-half-penny-averages`.

#### M3. 0024 Largest pay rise: a tie on the rounded percentage is treated as an exact tie

Kind: wrong answer accepted.

"If two rises tie exactly, return the earlier." A query that rounds the percentage first and then
ranks returns the earlier of two rises that only look equal after rounding. No test has such a
near tie.

Evidence (trap, `zz-ties-on-rounded-pct.sql`):

```sql
-- Ranks on the rounded percentage, so near-ties go to the earlier rise.
WITH changes AS (
    SELECT employee_id, effective_on,
           LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_salary,
           salary AS new_salary
    FROM salary_history
),
rises AS (
    SELECT employee_id, effective_on, previous_salary, new_salary,
           ROUND((new_salary - previous_salary) * 100.0 / previous_salary, 2) AS pct
    FROM changes WHERE new_salary > previous_salary
),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY pct DESC, effective_on) AS rn
    FROM rises
)
SELECT employee_id, effective_on, previous_salary, new_salary, pct AS rise_pct
FROM ranked WHERE rn = 1;
```

Build line: `✗ _w18-a/0024-largest-pay-rise/traps/zz-ties-on-rounded-pct.sql: passes every test.`

Proposed fix: new hidden test (50,000 to 55,001 is 10.002%, 55,001 to 60,503 is 10.0035%; both
show as 10.00, the later one wins). Expected output of existing tests unchanged.

```sql
-- name: Near ties
-- checks: Two rises that both round to 10.00 are not an exact tie: the one with the higher exact percentage is returned, even though it is the later one.
INSERT INTO salary_history VALUES
    (1, 41, '2019-04-01', 50000),
    (2, 41, '2021-04-01', 55001),
    (3, 41, '2023-04-01', 60503),
    (4, 42, '2020-01-01', 30000),
    (5, 42, '2022-01-01', 33000);
```

With it: `zz-ties-on-rounded-pct fails 10-near-ties`.

#### M4. 0022 Loan status at year end: `status_since` can be read two ways

Kind: two readings; the tests decide silently.

`status_since` is "the `changed_at` of the change that set that status". When a loan's last two
changes record the same status (`active`, then `active` again), reading 1 is the latest change
(the reference); reading 2 is the start of the unbroken run ("active since"). The body's "stood
at `defaulted` since then" leans towards reading 2. No hand-written test has a repeated status;
the generated test has exactly one such loan, so reading 2 fails with a one-row diff the learner
cannot explain from the statement.

Evidence (reading 2, run as an alt):

```sql
-- status_since is the start of the unbroken run of the current status, not the last row that repeated it.
WITH upto AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at DESC, change_id DESC) AS rn,
              LAG(status) OVER (PARTITION BY loan_id ORDER BY changed_at, change_id) AS prev_status
    FROM loan_status_changes WHERE changed_at < '2025-01-01'
),
cur AS (SELECT loan_id, status FROM upto WHERE rn = 1),
starts AS (
    SELECT u.loan_id, u.status, u.changed_at, u.change_id
    FROM upto u WHERE u.prev_status IS DISTINCT FROM u.status
)
SELECT DISTINCT ON (c.loan_id) c.loan_id, c.status, s.changed_at AS status_since
FROM cur c JOIN starts s ON s.loan_id = c.loan_id
ORDER BY c.loan_id, s.changed_at DESC, s.change_id DESC;
```

Build line: `✗ _w18-a/0022-loan-status-at-year-end/alt/zz-since-start-of-run.sql: fails _w18-a/0022-loan-status-at-year-end/tests/08-larger-dataset.gen.ts ("Larger dataset"): Right number of rows, but 1 expected row is missing and 1 row is not expected.`

Proposed fix (keeps the reference; expected output of existing tests unchanged):

- Statement, output table. Old: "the `changed_at` of the change that set that status (a
  timestamp)". New: "the `changed_at` of that latest change (a timestamp), even when the change
  before it recorded the same status".
- New hidden test, and keep the query above as a trap (`traps/since-start-of-run.sql`):

```sql
-- name: The same status recorded again
-- checks: status_since is the changed_at of the latest change, even when the change before it recorded the same status.
INSERT INTO loan_status_changes VALUES
    (90901, 351, 'active',     '2024-02-01 09:00:00'),
    (90902, 351, 'active',     '2024-06-01 09:00:00'),
    (90903, 352, 'in_arrears', '2024-03-01 02:00:00'),
    (90904, 352, 'in_arrears', '2024-09-01 02:00:00'),
    (90905, 352, 'active',     '2025-01-05 10:00:00');
```

With it: `zz-since-start-of-run fails 08-larger-dataset, 09-status-recorded-again`.

Other option: make the generator never repeat a status and add the data note "a change always
moves to a different status". That changes the expected output of test 08.

#### M5. 0016 Daily active users by platform: 10 to 16 June of any year is accepted

Kind: wrong answer accepted.

No test has events on 10 to 16 June of another year, so a filter on month and day numbers passes.
Less likely than H2/H3 (it needs two `EXTRACT`s), but the same hole.

Evidence (trap, `zz-any-year.sql`):

```sql
-- Checks month and day numbers only, any year.
SELECT occurred_at::date       AS activity_date,
       platform,
       COUNT(DISTINCT user_id) AS active_users
FROM events
WHERE EXTRACT(MONTH FROM occurred_at) = 6 AND EXTRACT(DAY FROM occurred_at) BETWEEN 10 AND 16
GROUP BY occurred_at::date, platform
ORDER BY activity_date, platform;
```

Build line: `✗ _w18-a/0016-daily-active-users-by-platform/traps/zz-any-year.sql: passes every test.`

Proposed fix: new hidden test. Expected output of existing tests unchanged.

```sql
-- name: The same week in other years
-- checks: Events on 10 to 16 June of 2023 and 2025 are outside the window.
INSERT INTO events VALUES
    (801, 1, 'web',     '2023-06-12 09:00:00'),
    (802, 2, 'ios',     '2023-06-15 21:30:00'),
    (803, 1, 'web',     '2024-06-11 08:10:00'),
    (804, 3, 'android', '2024-06-14 18:45:00'),
    (805, 3, 'android', '2025-06-10 07:00:00'),
    (806, 2, 'web',     '2025-06-16 23:00:00');
```

With it: `zz-any-year fails 08-other-years`.

#### M6. 0015 Above-average spend campaigns: comparing with the rounded average is accepted

Kind: wrong answer accepted.

"Strictly greater than that average" is only tested with averages that are whole pennies. A
campaign a penny above an average of 1000.005 is above it, but not above `ROUND(avg, 2)`.

Evidence (trap, `zz-rounded-avg.sql`):

```sql
-- Compares with the average rounded to 2 places.
SELECT campaign_id, name, spend
FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01'
  AND spend > (SELECT ROUND(AVG(spend), 2)
               FROM campaigns
               WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
```

Build line: `✗ _w18-a/0015-above-average-spend-campaigns/traps/zz-rounded-avg.sql: passes every test.`

Proposed fix: new hidden test. Expected output of existing tests unchanged.

```sql
-- name: A penny above the average
-- checks: The comparison is with the exact average: 1000.01 is above an average of 1000.005, although that average rounds to 1000.01.
INSERT INTO campaigns VALUES
    (1, 'Seed tray bundle', 'email',  '2025-03-03', 1000.00),
    (2, 'Compost week',     'search', '2025-03-17', 1000.01);
```

With it: `zz-rounded-avg fails 08-just-above-average`.

### Low

#### L1. 0021 Seven-day average of debits: do debits with no account count?

Kind: two readings; the tests agree with both.

The statement says "every transaction whose `direction` is `debit`, across all accounts". The
same `transactions` table in 0006, 0007, 0037 and 0051 says rows with a NULL `account_id`
"belong to no account" and are left out. A learner who has done those may drop them here. No
test has an unmatched debit in the window, so both answers pass today.

Evidence (reading 2, run as a trap; the only change is `AND t.account_id IS NOT NULL` in the join):

```sql
-- Leaves out debits with no account_id.
WITH calendar AS (
    SELECT d::date AS day
    FROM generate_series(date '2025-02-23', date '2025-03-31', interval '1 day') AS d
),
daily AS (
    SELECT c.day, COALESCE(SUM(t.amount), 0) AS debit_total
    FROM calendar AS c
    LEFT JOIN transactions AS t
           ON t.direction = 'debit' AND t.account_id IS NOT NULL
          AND t.posted_at >= c.day AND t.posted_at < c.day + 1
    GROUP BY c.day
),
averaged AS (
    SELECT day, debit_total,
           AVG(debit_total) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS avg_7_day
    FROM daily
)
SELECT day, ROUND(debit_total, 2) AS debit_total, ROUND(avg_7_day, 2) AS avg_7_day
FROM averaged WHERE day >= date '2025-03-01' ORDER BY day;
```

Build line: `✗ _w18-a/0021-seven-day-average-of-debits/traps/zz-drops-unmatched-debits.sql: passes every test.`

Proposed fix (expected output of existing tests unchanged):

- Statement. Old: "Money leaving the bank is every transaction whose `direction` is `debit`,
  across all accounts; credits don't count." New: "Money leaving the bank is every transaction
  whose `direction` is `debit`, on any account or on none (`account_id` can be NULL); credits
  don't count."
- New hidden test:

```sql
-- name: Unmatched debits
-- checks: A debit with no account_id is still money leaving the bank and counts in the daily total and the averages.
INSERT INTO transactions VALUES
    (70901, 5001, 'debit', 140.00, '2025-03-04 10:00:00', 'Insurance'),
    (70902, NULL, 'debit',  70.00, '2025-03-05 11:30:00', 'Unmatched card payment'),
    (70903, NULL, 'credit', 500.00, '2025-03-05 12:00:00', 'Unmatched transfer in');
```

With it: `zz-drops-unmatched-debits fails 09-unmatched-debits`.

#### L2. 0003 Longest activity streak: `alt/self-join-ends.sql` is 200 times slower than the reference

Kind: build (known lead, confirmed).

Timed alone in PGlite on test 09 (3,199 events, 30 users), six runs each: reference 2 to 5 ms,
`alt/lag-flags.sql` 3 to 4 ms, `alt/self-join-ends.sql` 467 to 525 ms. The gate is 1,000 ms, so
a loaded machine (the 1,074 ms run) fails the build. Three `--check` runs in a row passed here.
A learner who writes this approach still finishes well inside the browser's 3 s.

Evidence: `npx tsx _w18-a/_time0003.ts` printed
`alt/self-join-ends.sql 475 467 470 525 471 473`.

Proposed fix: cut test 09 to about half the events (the cost grows with the square of the days
per user), or drop this alt. Halving the data changes test 09's expected output; dropping the alt
changes nothing.

#### L3. 0035 Products bought together: sort by the rounded or the exact lift?

Kind: two readings; the tests agree with both.

"Then by `lift`, highest first" means the output column (rounded). A learner may sort by the
exact lift and round only for display. Two pairs whose exact lifts differ but round the same
would then swap. No test has such a pair, so both pass.

Evidence (alt sorting on the exact lift): `ORDER BY orders_together DESC, p.orders_together *
t.delivered_orders::numeric / (pa.orders_with * pb.orders_with) DESC, product_a, product_b` in
place of the reference's `ORDER BY`. Build: passes every test (no error line).

Proposed fix: statement only. Old: "then by `lift`, highest first". New: "then by `lift` as
shown (rounded), highest first". No test change needed.

A second alt, counting delivered orders from `order_items` instead of `orders` (so a delivered
order with no lines is not counted), also passes every test. No test has such an order; the
statement's "total number of delivered orders" means the `orders` table. No change proposed.

#### L4. 0051 Card spend quartile movers: midnight on 1 January 2025 is not pinned

Kind: wrong answer accepted (unlikely mistake).

`posted_at > '2025-01-01'` in place of `>=` passes every test. Test 05 pins 30 June, 1 July and
31 December, but no debit sits at exactly 00:00:00 on 1 January 2025.

Evidence (trap, `_w18-a/_hold/0051/zz-excl-jan1.sql`; the reference with one operator changed):

```sql
-- Leaves out midnight on 1 January 2025.
WITH spend AS (
    SELECT a.customer_id,
           SUM(t.amount) FILTER (WHERE t.posted_at <  timestamp '2025-07-01') AS h1_spend,
           SUM(t.amount) FILTER (WHERE t.posted_at >= timestamp '2025-07-01') AS h2_spend
    FROM transactions AS t
    JOIN accounts AS a ON a.account_id = t.account_id
    WHERE a.account_type = 'credit_card'
      AND t.direction = 'debit'
      AND t.posted_at > timestamp '2025-01-01'
      AND t.posted_at <  timestamp '2026-01-01'
    GROUP BY a.customer_id
),
quartiles AS (
    SELECT customer_id,
           NTILE(4) OVER (ORDER BY h1_spend DESC, customer_id) AS h1_quartile,
           NTILE(4) OVER (ORDER BY h2_spend DESC, customer_id) AS h2_quartile
    FROM spend
    WHERE h1_spend IS NOT NULL
      AND h2_spend IS NOT NULL
)
SELECT customer_id, h1_quartile, h2_quartile, h1_quartile - h2_quartile AS places_moved
FROM quartiles
WHERE h1_quartile <> h2_quartile;
```

Build line: `✗ _w18-a/0051-card-spend-quartile-movers/traps/zz-excl-jan1.sql: passes every test.`

Proposed fix: in test 05, move one first-half debit to `2025-01-01 00:00:00` (no change to the
expected output if the amount stays the same). Not run.

#### L5. 0013 Unique patients per clinic: an empty email

Kind: two readings; the tests agree with both.

Only a NULL email is "no email". An empty or all-space email is, by the statement, an email
(all such records at a clinic would be one patient). A learner may treat it as missing. No test
has one, so both pass.

Evidence (trap, `_w18-a/_hold/0013/zz-empty-email-as-missing.sql`):

```sql
-- Treats an empty or all-space email like a missing one.
SELECT clinic_id,
       COUNT(DISTINCT NULLIF(lower(trim(email)), '')) + COUNT(*) FILTER (WHERE NULLIF(trim(email), '') IS NULL) AS patients
FROM patients GROUP BY clinic_id;
```

Build line: `✗ _w18-a/0013-unique-patients-per-clinic/traps/zz-trims-all-whitespace-strips-inner.sql: passes every test.` (the file was renamed afterwards).

Proposed fix: statement only, one clause. Old: "A record with no email (`email` is NULL)". New:
"A record with no email (`email` is NULL; it is never an empty string)". No test change.

#### L6. 0047 Median time between funnel steps: the rounding rule cannot matter

Kind: wording; no wrong verdict.

Times are whole minutes, so a median is always a whole number or ends in .5. "Rounded to 1
decimal place" never changes a value: truncating, or rounding to 2 places, passes every test and
is not wrong.

Evidence: the reference with `ROUND(` replaced by `TRUNC(` passes every test
(`✗ _w18-a/0047-median-time-between-funnel-steps/traps/zz-trunc.sql: passes every test.`).

Proposed fix: none needed. Do not add these as traps: they are correct answers.

#### L7. Period ends written as "up to, but not including" (0006, 0016, 0019, 0022, 0026, 0051)

Kind: wrong answer accepted only on data the tests don't have.

All timestamps in the tests are whole seconds, so `<= '… 23:59:59'` passes everywhere. It would
miss an event at 23:59:59.5. The rewriters flagged this. It is not worth a test: a learner who
writes it gets the right verdict on every real row.

Evidence: not run as a separate probe; the block A log states it, and the test files have no
fractional seconds.

Proposed fix: none.

#### L8. 0040 Provider busy blocks: "blocks never join different days" cannot be tested

Kind: wording; no wrong verdict.

Because "every appointment starts and ends on the same date", a block can never reach the next
day. A query that partitions by provider only (not by day) passes every test and is right on any
legal data.

Evidence: the reference with `PARTITION BY provider_id, starts_at::date` changed to
`PARTITION BY provider_id` passes every test
(`✗ _w18-a/0040-provider-busy-blocks/traps/zz-no-day-partition.sql: passes every test.`).

Proposed fix: none needed. Do not add it as a trap.

## Probes that were caught (no finding)

These plausible mistakes were tried and the tests reject them, so they need no action:
0002 `SUM(DISTINCT …)`; 0006, 0016 exclusive start; 0008 2015 left out; 0010 `age()` day part;
0017 `LAG` default 0; 0018 "under 31 × 24 hours"; 0020 both week-1 edges; 0021 credits counted;
0022 cut-off at the start of 31 December; 0024 later rise on an exact tie; 0025 0-second plays
dropped, seconds rounded first; 0026 midnight 1 January left out; 0027 month taken from the
delivery; 0029 always adding the NULL row, strict "before the order"; 0032 direct reports
counting leavers; 0034 same-start order reversed, season start exclusive; 0036 whole-minute
lengths, rounding before the median; 0037 same-moment order reversed, first dip by lowest id,
0.00 counted as overdrawn; 0038 at the limit; 0041 `> 1000`; 0044 year filter on the previous
day, 1 January 2024 left out; 0047 strict order on either step, purchase without an in-order
signup; 0051 1 July in the first half, 1 January 2026 included, taking part judged on any card
transaction; 0052 data end taken with refunds; 0054 no-XP members placed after the last used
position; `TRUNC` for `ROUND` in 0004, 0012, 0019, 0020, 0021, 0023, 0024, 0025, 0027, 0035,
0036 and 0052.

Three surviving mutants change only one of two matching conditions, which no learner would
write, so they are not findings: 0015 with `<= '2026-01-01'` in the average's filter but not in
the outer one; 0051 with midnight on 1 July counted in both halves; 0038 with 1-second plays
dropped.

## Coverage

Problems with a finding: 0003 (L2), 0013 (L5), 0015 (M6), 0016 (M5, L7), 0019 (H1, H2, L7),
0021 (L1), 0022 (M4, L7), 0023 (M2), 0024 (M3), 0027 (H3), 0028 (M1), 0035 (L3), 0040 (L8),
0044 (H4), 0047 (L6), 0051 (L4, L7). 0006 and 0026 appear only in L7.

0001: clean
0002: clean
0004: clean
0005: clean
0006: clean (L7 note only)
0007: clean
0008: clean
0009: clean
0010: clean
0011: clean
0012: clean
0014: clean
0017: clean
0018: clean
0020: clean
0025: clean
0026: clean (L7 note only)
0029: clean
0030: clean
0031: clean
0032: clean
0033: clean
0034: clean
0036: clean
0037: clean
0038: clean
0039: clean
0041: clean
0042: clean
0043: clean
0045: clean
0046: clean
0048: clean
0049: clean
0050: clean
0052: clean
0053: clean
0054: clean

Notes on three clean ones:

- 0046: the rules dropped from the statement in chunk 17 (parameter names always lower case,
  values never empty) are still true of every test URL, and no test URL has a `?` after a `#`,
  so nothing a learner could assume about them changes a verdict.
- 0033: "exclusions before the top-three cut" reads unambiguously from the definition of a
  suggestion; test 06 and the trap `top-three-before-excluding` hold it.
- 0038: a 0-second play kept in the sweep (`seconds_watched >= 0`) passes every test and is
  correct: its end sorts before its start at the same instant, so it never adds to the count.

## Scratch files

`_w18-a/` holds the scratch copies with the new tests and `zz-` traps for the ten problems
above, `_w18-a/_hold/` the two Low traps (0013, 0051), and `_w18-a/_time0003.ts` the timing
script. Nothing under `problems/` was changed.

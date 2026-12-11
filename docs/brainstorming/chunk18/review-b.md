# Chunk 18 hostile review, block B: problems 0055 to 0107

Written 2026-12-11. Reviewer model: claude-fable-5-2.

## Summary

- **53 problems reviewed** (0055 to 0107). 30 have at least one finding. 23 are clean.
- **High: 0.** No correct answer was rejected. Natural variants (numeric, float8 and integer outputs, other correct query shapes) were run as alts across the range and all passed.
- **Medium: 19.** 18 are wrong answers that pass every hidden test, each confirmed by a build line. 1 is a statement with two readings (0059).
- **Low: 18.** 7 far-fetched wrong answers that pass; 3 wrong answers caught only by the large generated test; 5 wordings with an untested edge; 1 parsing rule no test data breaks (0061); 2 explanations that quote an old example.
- The biggest pattern: **7 problems never test the year.** A query that picks "October" or "June" by month number alone passes all of 0055, 0059, 0060, 0062, 0067, 0070 and 0077.
- Every proposed data fix below was applied in the scratch copy and the probe then failed, unless the finding says "not run".

How severity is used here. High: a correct answer is rejected, or a common mistake is accepted with a wrong result. Medium: a wrong answer a learner could plausibly write is accepted, or a fair second reading is decided silently by the tests. Low: a far-fetched wrong answer is accepted, a mistake is caught only by the generated test, or wording could mislead while the tests agree with both readings.

Known leads:

- 0081 (0.00 purchase): confirmed, finding 25. 0081 also has a second hole, finding 14.
- 0097 (unrounded fractions): closed, no change needed. Numeric and `real` answers both pass, because a column is compared with a tolerance as soon as either side is a float. Rounding to 6 or fewer places fails, as "not rounded" says it should.
- 0060 (1 s gate): not reproduced. 0060 was built several times here with no timing error. `--check` prints no timings, so the slowest query was not measured.
- 0071 and 0080 (explanations): both still correct, both quote numbers that are no longer in the statement. Findings 30 and 31.
- 0094 (worked example): correct. 110 over 5,100 is 2.1569%, which rounds to 2.16.

Scratch: `_w18-b/p0/` (0055 to 0067), `_w18-b/p1/` (0068 to 0080), `_w18-b/p2/_confirmed/` (0081 to 0094, trap and test files only), `_w18-b/p3/` (0095 to 0107). Probes are `traps/zz-*.sql` and `alt/zz-*.sql`. `_w18-b/tools` is a symlink to `tools/`; the generated tests import `../../../tools/lib/rng`, so a scratch folder two levels down needs it. Scratch copies that hold a proposed fix build green; take the added rows out to see the "passes every test" line again.

## Findings, most serious first


### 1. [Medium] Seven problems: the year is never tested (wrong accepted)

The statements all name the year ("October 2025", "June 2025", "season 2503 runs from 1 July 2025"). A learner who filters on the month number alone gets a wrong answer on any data that spans two years, and passes every hidden test, because no test has rows in the same months of another year. This is a common slip, and it is open in seven problems. None of the fixes changes the expected output of an existing test.

**0055 Members by posting activity.** Build line: `✗ …/0055-members-by-posting-activity/traps/zz-october-any-year.sql: passes every test.`

```sql
-- probe: October posts picked by month number, so posts from October of another year count too
WITH october AS (
    SELECT u.user_id, COUNT(p.post_id) AS posts
    FROM users u
    LEFT JOIN posts p ON p.user_id = u.user_id AND EXTRACT(MONTH FROM p.posted_at) = 10 AND p.deleted_at IS NULL
    WHERE u.account_status = 'active' AND u.joined_at < '2025-11-01'
    GROUP BY u.user_id)
SELECT CASE WHEN posts = 0 THEN 'none' WHEN posts <= 2 THEN 'light' ELSE 'regular' END AS activity, COUNT(*) AS members
FROM october GROUP BY 1;
```

Fix: append to `tests/03-period-edges.sql` (member 4203 has one October 2025 post and stays `light`). After the fix: `zz-october-any-year fails 03-period-edges`.

```sql
    (600209, 4203, 'text',  '2024-10-12 09:00:00', NULL),
    (600210, 4203, 'photo', '2024-10-20 18:30:00', NULL)
```

**0059 Drivers with a perfect month.** Build line: `✗ …/0059-drivers-with-a-perfect-month/traps/zz-june-any-year.sql: passes every test.`

```sql
-- probe: June by month number, any year
SELECT d.driver_id, d.full_name, COUNT(*) AS deliveries
FROM drivers d JOIN shipments s ON s.driver_id = d.driver_id
WHERE EXTRACT(MONTH FROM s.promised_date) = 6
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5 AND COUNT(*) FILTER (WHERE s.delivered_at IS NULL OR s.delivered_at::date > s.promised_date) = 0
ORDER BY deliveries DESC, d.driver_id;
```

Fix: append to `tests/04-month-edges.sql` a late June 2024 shipment for driver 132, who is perfect with 5 in June 2025. After the fix: `zz-june-any-year fails 04-month-edges`.

```sql
    (50318, 132, 'standard', '2024-06-10', '2024-06-12 10:00:00')
```

**0060 PC and console, not mobile.** Build line: `✗ …/0060-pc-and-console-not-mobile/traps/zz-months-any-year.sql: passes every test.`

```sql
-- probe: season by month number 7..9, any year
WITH season AS (SELECT player_id, platform FROM sessions WHERE EXTRACT(MONTH FROM started_at) BETWEEN 7 AND 9)
SELECT p.player_id, p.handle FROM players p
WHERE EXISTS (SELECT 1 FROM season s WHERE s.player_id = p.player_id AND s.platform='pc')
  AND EXISTS (SELECT 1 FROM season s WHERE s.player_id = p.player_id AND s.platform='console')
  AND NOT EXISTS (SELECT 1 FROM season s WHERE s.player_id = p.player_id AND s.platform='mobile');
```

Fix: append to `tests/04-other-seasons.sql` a mobile session in August 2024 for player 3301, who qualifies. After the fix: `zz-months-any-year fails 04-other-seasons`.

```sql
    (53014, 3301, 'mobile', '2024-08-03 09:00:00', '2024-08-03 09:20:00')
```

**0062 Healthy moderation record.** Build line: `✗ …/0062-healthy-moderation-record/traps/zz-quarter-any-year.sql: passes every test.`

```sql
-- probe: third quarter of any year
SELECT c.community_id, c.name, COUNT(*) AS reports,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') / COUNT(*), 1) AS within_24h_pct
FROM communities AS c JOIN reports AS r ON r.community_id = c.community_id
WHERE EXTRACT(QUARTER FROM r.reported_at) = 3
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') >= 0.9 * COUNT(*)
   AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00') <= r.reported_at + interval '72 hours')
ORDER BY within_24h_pct DESC, c.community_id;
```

Fix: append to `tests/08-quarter-edges.sql` a slow report from August 2024 for community 207, which is healthy at 90.0. After the fix: `zz-quarter-any-year fails 08-quarter-edges`.

```sql
    (920020, 207, 600777, 4101, 'spam', '2024-08-10 09:00:00', '2024-08-20 09:00:00')
```

**0067 Card spend share by category.** Build line: `✗ …/0067-card-spend-share-by-category/traps/zz-october-any-year.sql: passes every test.`

```sql
-- probe: October of any year
SELECT merchant_category, SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
FROM transactions
WHERE direction = 'debit' AND merchant_category IS NOT NULL AND EXTRACT(MONTH FROM posted_at) = 10
GROUP BY merchant_category ORDER BY spend DESC, merchant_category;
```

Fix: append to `tests/03-month-edges.sql`. After the fix: `zz-october-any-year fails 03-month-edges`.

```sql
    (70207, 5021, 'debit', 800.00, '2024-10-15 12:00:00', 'fuel', 'Ridgeway Services')
```

**0070 Every clinic, every visit type.**

Evidence, `traps/zz-month-no-year.sql`:

```sql
-- Filters on month number 3 without the year: a completed visit in March 2024 or 2026 is counted too.
SELECT c.clinic_id, v.visit_type, COUNT(a.appointment_id) AS completed_visits
FROM clinics c
CROSS JOIN visit_types v
LEFT JOIN appointments a
       ON a.clinic_id = c.clinic_id AND a.visit_type = v.visit_type
      AND a.status = 'completed' AND EXTRACT(MONTH FROM a.scheduled_at) = 3
WHERE v.is_active
GROUP BY c.clinic_id, v.visit_type;
```

Build line: `✗ …/0070-every-clinic-every-visit-type/traps/zz-month-no-year.sql: passes every test.`

Fix: add two rows to `tests/02-month-edges.sql` (and mention "March of another year" in its `-- checks:` line), or add a new small test. Checked in scratch with a new test:

```sql
-- name: March of other years
-- checks: Completed visits in March 2024 and March 2026 are outside March 2025 and count nowhere.
INSERT INTO clinics VALUES (6, 'Quayside', 'Kestwick');
INSERT INTO visit_types VALUES ('gp_checkup', 'GP check-up', true);
INSERT INTO appointments VALUES
    (5701, 1700, 6, 'gp_checkup', 'completed', '2025-03-11 09:00:00'),
    (5702, 1701, 6, 'gp_checkup', 'completed', '2024-03-11 09:00:00'),
    (5703, 1702, 6, 'gp_checkup', 'completed', '2026-03-20 15:30:00');
```

After the fix: `zz-month-no-year fails 07-zz-other-years`. Keep the probe as a trap. Expected output of existing tests: unchanged (new test only; if the rows go into test 02 instead, they are outside the window, so also unchanged).

**0077 Features that grew every month.**

Evidence, `traps/zz-months-no-year.sql`:

```sql
-- Picks January to June by month number and never checks the year, so uses from the first half of 2024 are mixed in.
WITH m AS (
    SELECT feature, EXTRACT(MONTH FROM used_at)::int AS mo, COUNT(DISTINCT user_id) AS u
    FROM feature_uses WHERE EXTRACT(MONTH FROM used_at) <= 6 GROUP BY 1, 2
),
p AS (
    SELECT feature,
           COALESCE(MAX(u) FILTER (WHERE mo = 1), 0) a, COALESCE(MAX(u) FILTER (WHERE mo = 2), 0) b,
           COALESCE(MAX(u) FILTER (WHERE mo = 3), 0) c, COALESCE(MAX(u) FILTER (WHERE mo = 4), 0) d,
           COALESCE(MAX(u) FILTER (WHERE mo = 5), 0) e, COALESCE(MAX(u) FILTER (WHERE mo = 6), 0) f
    FROM m GROUP BY 1
)
SELECT feature, f AS june_users FROM p
WHERE b > a AND c > b AND d > c AND e > d AND f > e
ORDER BY f DESC, feature;
```

Build line: `✗ …/0077-features-that-grew-every-month/traps/zz-months-no-year.sql: passes every test.`

Fix: append three rows to `tests/06-window-edges.sql` (backlinks has 1 user in January 2025 and 2 in February 2025; three more January users from 2024 make January look bigger than February):

```sql
    (4901, 301, 'backlinks', '2024-01-09 10:00:00'),
    (4902, 302, 'backlinks', '2024-01-15 11:00:00'),
    (4903, 303, 'backlinks', '2024-01-22 12:00:00')
```

After the fix: `zz-months-no-year fails 06-window-edges`. Expected output of existing tests: unchanged (the rows are outside the window).

### 2. [Medium] 0062 Healthy moderation record: the 90% rule on the rounded percentage passes (wrong accepted)

The statement says "by the exact share". A learner who filters on the percentage they return (`within_24h_pct >= 90`) lets in a community at 89.95%, which shows as 90.0. No test has a share between 89.95% and 90%; the smallest case is 188 of 209.

Build line: `✗ …/0062-healthy-moderation-record/traps/zz-rounded-threshold.sql: passes every test.`

```sql
-- probe: tests the 90% rule on the rounded percentage, so 89.95% passes as 90.0
SELECT c.community_id, c.name, COUNT(*) AS reports,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') / COUNT(*), 1) AS within_24h_pct
FROM communities AS c JOIN reports AS r ON r.community_id = c.community_id
WHERE r.reported_at >= '2025-07-01' AND r.reported_at < '2025-10-01'
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND ROUND(100.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') / COUNT(*), 1) >= 90
   AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00') <= r.reported_at + interval '72 hours')
ORDER BY within_24h_pct DESC, c.community_id;
```

Fix: one new hidden test, shared with the next finding. It builds its rows with `generate_series`, which the build accepts in a test file. After the fix: `zz-rounded-threshold fails 10-rounding-is-for-show` and `zz-order-unrounded fails 10-rounding-is-for-show`. No existing expected output changes. If test data must stay as plain `VALUES` rows, put these three communities in the generator of test 09 instead.

```sql
-- name: Rounding is only for show
-- checks: 188 of 209 is 89.95%, which shows as 90.0 but is below 90%, so that community is out; 149 of 164 and 10 of 11 both show 90.9 and tie, so they are ordered by community_id, not by the unrounded share.
INSERT INTO communities VALUES
    (301, 'Hedgerow Foragers', '2024-02-01 09:00:00'),
    (302, 'Dry Stone Wallers', '2024-03-01 09:00:00'),
    (303, 'Canal Boat Life',   '2024-04-01 09:00:00');

-- Community 301: 164 reports, the first 149 resolved in an hour, the rest in 30 hours.
INSERT INTO reports
SELECT 930000 + g, 301, 610000 + g, 4000 + g, 'spam',
       timestamp '2025-07-02 08:00:00' + g * interval '6 hours',
       timestamp '2025-07-02 08:00:00' + g * interval '6 hours' + CASE WHEN g <= 149 THEN interval '1 hour' ELSE interval '30 hours' END
FROM generate_series(1, 164) AS g;

-- Community 302: 11 reports, 10 resolved in an hour.
INSERT INTO reports
SELECT 931000 + g, 302, 620000 + g, 4000 + g, 'abuse',
       timestamp '2025-08-01 10:00:00' + g * interval '1 day',
       timestamp '2025-08-01 10:00:00' + g * interval '1 day' + CASE WHEN g <= 10 THEN interval '1 hour' ELSE interval '30 hours' END
FROM generate_series(1, 11) AS g;

-- Community 303: 209 reports, 188 resolved in an hour.
INSERT INTO reports
SELECT 932000 + g, 303, 630000 + g, 4000 + g, 'other',
       timestamp '2025-07-01 12:00:00' + g * interval '6 hours',
       timestamp '2025-07-01 12:00:00' + g * interval '6 hours' + CASE WHEN g <= 188 THEN interval '1 hour' ELSE interval '30 hours' END
FROM generate_series(1, 209) AS g;
```


### 3. [Medium] 0062 Healthy moderation record: ordering by the unrounded share passes (wrong accepted)

The statement says to order by `within_24h_pct` "as returned (rounded)". Ordering by the exact share gives a different order whenever two communities show the same rounded figure. In every test, communities that tie on the rounded figure also tie exactly (100.0 and 100.0), so the rule is never checked.

Build line: `✗ …/0062-healthy-moderation-record/traps/zz-order-unrounded.sql: passes every test.`

```sql
-- probe: orders by the unrounded share, so two communities that both show 90.9 can come out in the wrong order
SELECT c.community_id, c.name, COUNT(*) AS reports,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') / COUNT(*), 1) AS within_24h_pct
FROM communities AS c JOIN reports AS r ON r.community_id = c.community_id
WHERE r.reported_at >= '2025-07-01' AND r.reported_at < '2025-10-01'
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') >= 0.9 * COUNT(*)
   AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00') <= r.reported_at + interval '72 hours')
ORDER BY 1.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') / COUNT(*) DESC, c.community_id;
```

Fix: the new test in the finding above (149 of 164 and 10 of 11 both show 90.9; the lower `community_id` has the lower exact share).

### 4. [Medium] 0098 Shipments still open at the end of March: a fixed list of open statuses passes (wrong accepted)

The statement says a shipment is open unless its status is `delivered`. A learner who lists the
three open statuses seen in the sample passes every test. Every test uses only `in_transit`,
`held_at_depot`, `out_for_delivery`, `delivered` and NULL.

Evidence, `traps/zz-known-open-statuses.sql`:

```sql
-- Lists the open statuses seen in the sample instead of "anything but delivered": a status the sample doesn't show is dropped.
SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE picked_up_at >= '2025-03-01' AND picked_up_at < '2025-04-01'
  AND (status IS NULL OR status IN ('in_transit', 'held_at_depot', 'out_for_delivery'))
ORDER BY picked_up_at, shipment_id;
```

Build line: `✗ …/0098-shipments-still-open-end-of-march/traps/zz-known-open-statuses.sql: passes every test.`

Fix: a new hidden test (no existing expected output changes). Verified: with it the probe
`fails 90-statuses-not-in-the-sample`.

```sql
-- name: Statuses not in the sample
-- checks: A shipment is open unless its status is delivered, whatever the status says: customs_hold and awaiting_collection are open too, so a fixed list of the open statuses seen in the sample misses them.
INSERT INTO shipments VALUES
    (50801, 6, 'express',  '2025-03-11 09:20:00', 'customs_hold'),
    (50802, 6, 'standard', '2025-03-12 15:45:00', 'delivered'),
    (50803, 2, 'standard', '2025-03-19 08:05:00', 'awaiting_collection'),
    (50804, 2, 'next_day', '2025-03-21 17:30:00', 'in_transit'),
    (50805, 4, 'standard', '2025-04-02 10:00:00', 'customs_hold');
```

Keep the probe as a trap.

### 5. [Medium] 0086 Referral to first session on time: a session at the same moment as the assessment passes (wrong accepted)

The statement says the session must be "strictly later than the assessment's time". No test has a session with the same `scheduled_at` as the assessment, so "at or after" passes.

Evidence: reference with `s.scheduled_at > a.assessed_at` changed to `>=`.
```sql
-- Accepts a session at the very same moment as the assessment (>= instead of >).
WITH assessed AS (
    SELECT r.referral_id, MIN(a.scheduled_at) AS assessed_at
    FROM referrals r
    JOIN appointments a ON a.referral_id = r.referral_id
    WHERE a.visit_type = 'physio_assessment' AND a.status = 'completed'
      AND a.scheduled_at::date BETWEEN r.referred_on AND r.referred_on + 14
    GROUP BY r.referral_id
),
started AS (
    SELECT DISTINCT a.referral_id
    FROM assessed a
    JOIN appointments s ON s.referral_id = a.referral_id
    WHERE s.visit_type = 'physio_session' AND s.status = 'completed'
      AND s.scheduled_at >= a.assessed_at
      AND s.scheduled_at::date <= a.assessed_at::date + 28
)
SELECT date_trunc('month', r.referred_on)::date AS referral_month,
       COUNT(*) AS referrals, COUNT(a.referral_id) AS assessed_in_time, COUNT(s.referral_id) AS started_in_time,
       ROUND(100.0 * COUNT(s.referral_id) / COUNT(*), 1) AS started_pct
FROM referrals r
LEFT JOIN assessed a ON a.referral_id = r.referral_id
LEFT JOIN started  s ON s.referral_id = r.referral_id
GROUP BY 1 ORDER BY 1;
```
Build line: `✗ …/0086-referral-to-first-session-on-time/traps/zz-session-same-moment.sql: passes every test.`

Fix: add to `tests/08-same-day-steps.sql` a referral whose only session shares the assessment's timestamp, and keep the SQL above as `traps/session-at-the-same-moment.sql`.
```sql
-- referrals
    (47005, 1705, '2025-10-21'),
-- appointments
    (5708, 1705, 47005, 'physio_assessment', 'completed', '2025-10-23 11:00:00'),
    (5709, 1705, 47005, 'physio_session',    'completed', '2025-10-23 11:00:00'),
```
Changes the expected output of test 08 (one more referral, assessed, not started). No statement change.

### 6. [Medium] 0086 Referral to first session on time: midnight at the start of day 15 passes (wrong accepted)

A timestamp `BETWEEN referred_on AND referred_on + 15` takes in an assessment at exactly 00:00:00 on day 15. Test 04 has day-15 appointments, but none at midnight. The same slip on the 28-day window (`<= assessed_at::date + 29`) is open in the same way.

Evidence: reference with the 14-day line changed to `AND a.scheduled_at BETWEEN r.referred_on AND r.referred_on + 15` (file: `_w18-b/p2/_confirmed/0086-trap-day-15-midnight.sql`).
Build line: `✗ …/0086-referral-to-first-session-on-time/traps/zz-14x24h.sql: passes every test.`

Fix: in `tests/04-last-day-of-each-window.sql` add one referral assessed at 00:00:00 on day 15 (not assessed in time) and one assessed in time whose only session is at 00:00:00 on day 29 (not started). Example with fresh ids:
```sql
-- referrals
    (49001, 1901, '2025-06-02'),
    (49002, 1902, '2025-06-02'),
-- appointments
    (5901, 1901, 49001, 'physio_assessment', 'completed', '2025-06-17 00:00:00'),
    (5902, 1902, 49002, 'physio_assessment', 'completed', '2025-06-03 09:00:00'),
    (5903, 1902, 49002, 'physio_session',    'completed', '2025-07-02 00:00:00'),
```
Changes test 04's expected output (a June row, or bigger June counts). No statement change.

The ready trap:

```sql
-- Timestamp BETWEEN the referral day and day 15: midnight at the start of day 15 still counts as in time.
WITH assessed AS (
    -- Step 2: the earliest completed assessment dated from the referral day to 14 days after it.
    SELECT r.referral_id, MIN(a.scheduled_at) AS assessed_at
    FROM referrals r
    JOIN appointments a ON a.referral_id = r.referral_id
    WHERE a.visit_type = 'physio_assessment'
      AND a.status = 'completed'
      AND a.scheduled_at BETWEEN r.referred_on AND r.referred_on + 15
    GROUP BY r.referral_id
),
started AS (
    -- Step 3: a completed session after that assessment, dated at most 28 days after it.
    SELECT DISTINCT a.referral_id
    FROM assessed a
    JOIN appointments s ON s.referral_id = a.referral_id
    WHERE s.visit_type = 'physio_session'
      AND s.status = 'completed'
      AND s.scheduled_at > a.assessed_at
      AND s.scheduled_at::date <= a.assessed_at::date + 28
)
SELECT date_trunc('month', r.referred_on)::date AS referral_month,
       COUNT(*)              AS referrals,
       COUNT(a.referral_id)  AS assessed_in_time,
       COUNT(s.referral_id)  AS started_in_time,
       ROUND(100.0 * COUNT(s.referral_id) / COUNT(*), 1) AS started_pct
FROM referrals r
LEFT JOIN assessed a ON a.referral_id = r.referral_id
LEFT JOIN started  s ON s.referral_id = r.referral_id
GROUP BY 1
ORDER BY 1;
```

### 7. [Medium] 0058 Win-back offer eligibility: "whatever its date" is never tested (wrong accepted)

Rule 5 says a suppression row counts "whatever its date". The list is drawn up "as of 00:00 on 1 July 2026", and rule 2 uses that date, so a learner may also ignore suppression rows added after it. No test has a suppression row dated on or after 1 July 2026.

Build line: `✗ …/0058-win-back-offer-eligibility/traps/zz-suppression-before-report.sql: passes every test.`

```sql
-- probe: only suppression rows added before the report date count
SELECT c.customer_id, c.email FROM customers c
WHERE c.last_order_at >= '2026-01-02' AND c.last_order_at < '2026-04-03'
  AND (c.unsubscribed_at IS NULL OR c.unsubscribed_at >= '2026-07-01')
  AND c.marketing_opt_in AND (c.country IN ('GB','IE') OR c.is_vip)
  AND NOT EXISTS (SELECT 1 FROM suppression_list s WHERE s.customer_id = c.customer_id AND s.added_at < '2026-07-01')
ORDER BY c.customer_id;
```

Fix: append one customer and one suppression row to `tests/03-null-in-suppression-list.sql`. After the fix: `zz-suppression-before-report fails 03-null-in-suppression-list`. Expected output unchanged (the new customer is suppressed, so not listed).

```sql
-- customers
    (5207, 'gus.t@post.example', 'GB', false, true, NULL, '2026-02-20 10:00:00')
-- suppression_list
    (26, 5207, 'complaint', '2026-07-02 09:00:00')
```


### 8. [Medium] 0100 Double-booked clinicians: comparing only same-day appointments passes (wrong accepted)

A learner who first pairs up appointments that start on the same date (a common way to cut the
self-join down) misses a late slot that runs past midnight into an early slot the next day. No
test has a slot that crosses midnight.

Evidence, `traps/zz-same-day-only.sql`:

```sql
-- Only compares appointments that start on the same calendar day, so a slot that runs past midnight never clashes with one early the next day.
WITH s AS (SELECT *, scheduled_at + make_interval(mins => duration_min) AS ends_at
           FROM appointments WHERE status <> 'cancelled')
SELECT a.provider_id, a.appointment_id, b.appointment_id AS other_appointment_id,
       (EXTRACT(EPOCH FROM LEAST(a.ends_at, b.ends_at) - GREATEST(a.scheduled_at, b.scheduled_at)) / 60)::int AS overlap_minutes
FROM s a JOIN s b ON a.provider_id = b.provider_id AND a.appointment_id < b.appointment_id
 AND a.scheduled_at::date = b.scheduled_at::date
 AND a.scheduled_at < b.ends_at AND b.scheduled_at < a.ends_at
ORDER BY 1, 2, 3;
```

Build line: `✗ …/0100-double-booked-clinicians/traps/zz-same-day-only.sql: passes every test.`

Fix: a new hidden test (no existing expected output changes). Verified: the probe then
`fails 90-across-midnight`. The statement needs no change: "their slots share time" already
covers it.

```sql
-- name: Across midnight
-- checks: A late slot that runs past midnight clashes with an early slot the next day (15 minutes shared), although the two start on different dates; slots at the same clock time on different days still don't clash.
INSERT INTO appointments VALUES
    (5801, 1801, 160, 'completed', '2025-03-10 23:40:00', 45),
    (5802, 1802, 160, 'scheduled', '2025-03-11 00:10:00', 30),
    (5803, 1803, 160, 'completed', '2025-03-11 23:40:00', 15),
    (5804, 1804, 161, 'completed', '2025-03-10 23:30:00', 30),
    (5805, 1805, 161, 'completed', '2025-03-11 00:00:00', 30);
```

Keep the probe as a trap.

### 9. [Medium] 0084 Retention triangle: the cut-off taken from `ended_at` passes (wrong accepted)

The cut-off date is the date of the latest `started_at`. A query that uses the latest `ended_at` passes every test, because no test's last session runs past midnight into a day that changes which month is observable.

Evidence: reference with the last CTE changed to `SELECT MAX(ended_at)::date AS last_day FROM sessions` (full file: `_w18-b/p2/_confirmed/0084-trap-cutoff-ended-at.sql`).
Build line: `✗ …/0084-retention-triangle-by-join-month/traps/zz-cutoff-ended-at.sql: passes every test.`

Fix: in `tests/08-cut-off-on-the-last-day.sql` (or a new test) make the latest session start late on the last-but-one day of a month and end after midnight, for example:
```sql
-- players
    (3801, 'ashgrove', '2025-07-04 10:00:00'),
-- sessions (this is the latest session in the test)
    (58001, 3801, '2025-07-04 10:05:00', '2025-07-04 10:40:00'),
    (58002, 3801, '2025-08-30 23:40:00', '2025-08-31 00:25:00'),
```
Here the cut-off is 30 August, so August (month 1 of the July cohort) is blank; by `ended_at` it would be 31 August and August would show 100.0. Simplest as a new small test `10-last-session-ends-after-midnight.sql` so no existing expected output changes. Add the probe as `traps/cut-off-from-ended-at.sql`.

The ready trap:

```sql
-- Takes the cut-off from the latest ended_at instead of the latest started_at.
WITH cohorts AS (
    SELECT player_id, joined_at, date_trunc('month', joined_at)::date AS join_month
    FROM players
),
activity AS (
    -- One row per player per month they played in, counted in calendar months from the join
    -- month. Linked guest sessions from before joined_at are not activity.
    SELECT DISTINCT c.player_id,
           (EXTRACT(YEAR FROM s.started_at) * 12 + EXTRACT(MONTH FROM s.started_at))
         - (EXTRACT(YEAR FROM c.join_month) * 12 + EXTRACT(MONTH FROM c.join_month)) AS month_number
    FROM cohorts c
    JOIN sessions s ON s.player_id = c.player_id
                   AND s.started_at >= c.joined_at
),
grid AS (
    -- LEFT JOIN keeps players who never played in the cohort size.
    SELECT c.join_month,
           COUNT(DISTINCT c.player_id)                                 AS cohort_size,
           COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 0) AS active_0,
           COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 1) AS active_1,
           COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 2) AS active_2,
           COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 3) AS active_3
    FROM cohorts c
    LEFT JOIN activity a ON a.player_id = c.player_id
    GROUP BY c.join_month
),
cut_off AS (
    SELECT MAX(ended_at)::date AS last_day FROM sessions
)
-- Month k is observable when it ends on or before the cut-off date, that is when the month
-- after it starts no later than the day after the cut-off.
SELECT g.join_month,
       g.cohort_size,
       CASE WHEN g.join_month + interval '1 month'  <= o.last_day + 1
            THEN ROUND(100.0 * g.active_0 / g.cohort_size, 1) END AS month_0,
       CASE WHEN g.join_month + interval '2 months' <= o.last_day + 1
            THEN ROUND(100.0 * g.active_1 / g.cohort_size, 1) END AS month_1,
       CASE WHEN g.join_month + interval '3 months' <= o.last_day + 1
            THEN ROUND(100.0 * g.active_2 / g.cohort_size, 1) END AS month_2,
       CASE WHEN g.join_month + interval '4 months' <= o.last_day + 1
            THEN ROUND(100.0 * g.active_3 / g.cohort_size, 1) END AS month_3
FROM grid g
CROSS JOIN cut_off o
ORDER BY g.join_month;
```

### 10. [Medium] 0082 New subscriptions against same days last year: the `plan` tie-break is never tested (wrong accepted)

The statement orders by `screen_limit`, then by `plan`. No test has two plans with the same `screen_limit`, so any second sort key (or none) passes.

Evidence:
```sql
-- Breaks screen_limit ties by plan descending instead of ascending.
WITH w AS (SELECT MAX(started_at)::date AS cut_day FROM subscriptions),
counts AS (
 SELECT p.plan, p.screen_limit,
  COUNT(s.subscription_id) FILTER (WHERE s.started_at >= (date_trunc('year', cut_day) - interval '1 year') AND s.started_at < (cut_day - interval '1 year')::date + 1) AS last_year_subs,
  COUNT(s.subscription_id) FILTER (WHERE s.started_at >= date_trunc('year', cut_day) AND s.started_at < cut_day + 1) AS this_year_subs
 FROM plans p CROSS JOIN w LEFT JOIN subscriptions s ON s.plan = p.plan
 GROUP BY p.plan, p.screen_limit)
SELECT plan, last_year_subs, this_year_subs,
       ROUND(100.0 * (this_year_subs - last_year_subs) / NULLIF(last_year_subs, 0), 1) AS growth_pct
FROM counts ORDER BY screen_limit, plan DESC;
```
Build line: `✗ …/0082-new-subscriptions-against-same-days-last-year/traps/zz-order-plan-desc.sql: passes every test.`

Fix: add one plan to `tests/04-a-tier-missing-from-a-window.sql` that shares a screen limit and sorts before its twin, inserted after it: `('duo', 2)` after `('standard', 2)`, with no subscriptions (it shows 0, 0, NULL). Changes the expected output of test 04 (one more row). Keep the probe as `traps/tie-broken-the-wrong-way.sql`. No statement change.

### 11. [Medium] 0067 Card spend share by category: ordering by the rounded share passes (wrong accepted)

The statement orders by `spend`. Ordering by `share_pct` gives the same order unless two categories with different spend show the same rounded share. No test has that.

Build line: `✗ …/0067-card-spend-share-by-category/traps/zz-order-by-share.sql: passes every test.`

```sql
-- probe: orders by the rounded share instead of spend
SELECT merchant_category, SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
FROM transactions
WHERE direction = 'debit' AND merchant_category IS NOT NULL AND posted_at >= '2025-10-01' AND posted_at < '2025-11-01'
GROUP BY merchant_category ORDER BY share_pct DESC, merchant_category;
```

Fix: a new hidden test. It also closes finding 15. After the fix: `zz-order-by-share fails 08-shares-that-round-alike`. No existing expected output changes.

```sql
-- name: Shares that round alike
-- checks: Travel (1001.00) and dining (1000.00) both show 10.0 but travel spent more, so it comes first: the order is by spend, not by the rounded share. A card purchase with no account still counts.
INSERT INTO transactions VALUES
    (70701, 5071, 'debit', 1000.00, '2025-10-04 19:30:00', 'dining',    'The Copper Spoon'),
    (70702, 5072, 'debit', 7999.00, '2025-10-10 10:00:00', 'groceries', 'Harlow Fresh Market'),
    (70703, NULL, 'debit', 1001.00, '2025-10-12 08:15:00', 'travel',    'Bluewing Air');
```


### 12. [Medium] 0066 Cast list in billing order: leaving out the final ORDER BY passes (wrong accepted)

The commonest mistake of all, and it passes all 6 tests in the join-and-group form. The rows do come back in `title_id` order, because Postgres sorts by the grouping columns to feed the ordered `STRING_AGG`. So the learner's result is right every time, but only by accident of the plan, and they are told a query with no `ORDER BY` is correct.

Build line: `✗ …/0066-cast-list-in-billing-order/traps/zz-no-final-order.sql: passes every test.`

```sql
-- probe: no ORDER BY on the result
SELECT t.title_id, t.name, STRING_AGG(c.performer, ', ' ORDER BY c.billing_position) AS cast_list
FROM titles t LEFT JOIN cast_credits c ON c.title_id = t.title_id
WHERE t.genre = 'drama' AND t.release_year BETWEEN 2021 AND 2023
GROUP BY t.title_id, t.name;
```

The same slip in the correlated-subquery form is caught: `zz-no-final-order-subquery fails 01-sample, 05-same-name-and-solo, 06-whole-catalogue`.

Fix: none found with data. The planner sorts whatever the rows are, so no test row can catch it. Options: accept it (the result is always in order), or add a line to `explanation.md` under Common mistakes saying the order here is a side effect and the `ORDER BY` is still needed. Not a statement or test change.


### 13. [Medium] 0059 Drivers with a perfect month: "or if it hasn't been delivered yet" reads two ways (two readings)

Statement: "A shipment belongs to June 2025 if its `promised_date` is from 1 to 30 June 2025, whenever it was delivered, or if it hasn't been delivered yet." Read as grammar, this says a shipment belongs to June if it was promised in June **or** if it is still out, whatever month it was promised for. The next sentence ("Shipments promised for other months don't count") points the other way. The tests take the promised-date reading; the other reading fails:

```sql
-- every undelivered shipment belongs to June
SELECT d.driver_id, d.full_name, COUNT(*) AS deliveries
FROM drivers d JOIN shipments s ON s.driver_id = d.driver_id
WHERE (s.promised_date >= DATE '2025-06-01' AND s.promised_date < DATE '2025-07-01') OR s.delivered_at IS NULL
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5 AND COUNT(*) FILTER (WHERE s.delivered_at IS NULL OR s.delivered_at::date > s.promised_date) = 0
ORDER BY deliveries DESC, d.driver_id;
```

Build line: `zz-undelivered-any-month fails 02-still-out, 08-three-months-of-drivers`.

Fix, statement only. Old: "…from 1 to 30 June 2025, whenever it was delivered, or if it hasn't been delivered yet." New: "…from 1 to 30 June 2025, whenever it was delivered and even if it hasn't been delivered yet." No test change.


### 14. [Low] 0081 Card spend year on year: requiring an `account_id` passes (wrong accepted)

`account_id` can be NULL and the sample shows an "unmatched" row. A learner may drop rows with no account. The statement defines a card purchase only as a `debit` with a category, so that is wrong, but every NULL-account row in the tests is an uncategorised credit.

Evidence: reference plus `AND account_id IS NOT NULL` in the `monthly` CTE (file: `_w18-b/p2/_confirmed/0081-trap-needs-account.sql`).
Build line: `✗ …/0081-card-spend-year-on-year/traps/zz-needs-account.sql: passes every test.`

Fix: add one row to `tests/05-refunds-and-other-payments.sql`:
```sql
    (70413, NULL, 'debit', 25.00, '2025-10-05 12:00:00', 'dining', 'Saffron Yard, account unmatched'),
```
Changes test 05's expected October 2025 spend (40.00 → 65.00). Add the probe as a trap. Optional wording: "A **card purchase** is a `debit` with a `merchant_category`" → "… is any `debit` with a `merchant_category`, whatever its `account_id`".

Rated Low here (the part reviewer had it Medium): the only NULL-account row a learner sees is an uncategorised credit, so there is little reason to add this filter. The ready trap:

```sql
-- Also requires account_id IS NOT NULL, which the statement never asks for: a card purchase on an unmatched account is dropped.
WITH monthly AS (
    SELECT date_trunc('month', posted_at)::date AS month, SUM(amount) AS spend
    FROM transactions
    WHERE direction = 'debit' AND merchant_category IS NOT NULL AND account_id IS NOT NULL
    GROUP BY 1
)
SELECT cur.month, cur.spend, COALESCE(prev.spend, 0) AS spend_year_before,
       ROUND(100 * (cur.spend - prev.spend) / prev.spend, 1) AS growth_pct
FROM monthly cur
LEFT JOIN monthly prev ON prev.month = (cur.month - interval '1 year')::date
WHERE cur.month >= '2025-01-01' AND cur.month < '2026-01-01'
ORDER BY cur.month;
```

### 15. [Low] 0067 Card spend share by category: requiring an `account_id` passes (wrong accepted)

The same slip as the finding above, in the sister problem. Build line: `✗ …/0067-card-spend-share-by-category/traps/zz-empty-category-kept.sql: passes every test.`

```sql
-- probe: account_id must be known (drops card purchases with no account)
SELECT merchant_category, SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
FROM transactions
WHERE direction = 'debit' AND merchant_category IS NOT NULL AND account_id IS NOT NULL AND posted_at >= '2025-10-01' AND posted_at < '2025-11-01'
GROUP BY merchant_category ORDER BY spend DESC, merchant_category;
```

Fix: the new test in finding 11 has a card purchase with no account. After it: `zz-empty-category-kept fails 08-shares-that-round-alike`.

### 16. [Low] 0057 Unique newsletter subscribers: removing every space passes (wrong accepted)

The rule is "remove the spaces at the start and end". Removing all spaces passes, because no test email has a space in the middle. Build line: `✗ …/0057-unique-newsletter-subscribers/traps/zz-strip-all-spaces.sql: passes every test.`

```sql
-- probe: removes every space, not only those at the ends
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at,
           regexp_replace(lower(replace(email,' ','')), '\+[^@]*@', '@') AS subscriber
    FROM newsletter_signups WHERE replace(email,' ','') <> ''),
first_signup AS (
    SELECT DISTINCT ON (subscriber) subscriber, source FROM cleaned ORDER BY subscriber, signed_up_at, signup_id)
SELECT source, COUNT(*) AS subscribers FROM first_signup GROUP BY source;
```

Fix: append to `tests/02-case-and-padding.sql`. After the fix: `zz-strip-all-spaces fails 02-case-and-padding`. **Changes test 02's expected output** (two more subscribers: `popup` and `quiz` each gain one).

```sql
    (9,  'jo lee@post.example', 'popup', '2025-05-08 09:00:00'),
    (10, 'jolee@post.example',  'quiz',  '2025-05-09 09:00:00')
```


### 17. [Low] 0079 Applicant records to merge: removing every space in the email passes (wrong accepted)

Evidence, `traps/zz-email-inner-spaces.sql`:

```sql
-- Removes every space in the email, not only those at the ends, so 'lee park@…' and 'leepark@…' become one person.
WITH c AS (
    SELECT applicant_id, created_at, NULLIF(LOWER(REPLACE(email, ' ', '')), '') AS k,
           (NULLIF(TRIM(phone), '') IS NOT NULL)::int + (NULLIF(TRIM(cv_url), '') IS NOT NULL)::int
         + (NULLIF(TRIM(portfolio_url), '') IS NOT NULL)::int AS filled
    FROM applicants
),
r AS (
    SELECT applicant_id, FIRST_VALUE(applicant_id) OVER w AS kept_id, ROW_NUMBER() OVER w AS rn
    FROM c WHERE k IS NOT NULL
    WINDOW w AS (PARTITION BY k ORDER BY filled DESC, created_at, applicant_id)
)
SELECT applicant_id AS removed_id, kept_id FROM r WHERE rn > 1 ORDER BY 1;
```

Build line: `✗ …/0079-applicant-records-to-merge/traps/zz-email-inner-spaces.sql: passes every test.`

Fix: add two rows to `tests/02-case-and-spaces.sql` (its checks line already says "an email with a different character in the middle doesn't"):

```sql
    (2007, 'Lee Park', 'lee park@mail.example', NULL, NULL, NULL, '2025-06-06 09:00:00'),
    (2008, 'Lee Park', 'leepark@mail.example',  NULL, NULL, NULL, '2025-06-07 09:00:00')
```

After the fix: `zz-email-inner-spaces fails 02-case-and-spaces`. Expected output of existing tests: unchanged (the two records don't match, so no new rows).

### 18. [Low] 0063 Reconcile lab result exports: two over-eager cleanings pass (wrong accepted)

"No other cleaning is needed", but two extra cleanings pass every test: removing every space in code and unit, and treating an empty unit as blank (NULL). No test has an inner space, or an empty unit against a NULL one.

Build lines: `✗ …/0063-reconcile-lab-result-exports/traps/zz-strip-all-spaces.sql: passes every test.` and `✗ …/traps/zz-empty-unit-is-blank.sql: passes every test.`

```sql
-- probe: removes every space from code and unit, not only those at the ends
WITH lab AS (SELECT patient_id, upper(replace(test_code,' ','')) AS test_code, taken_on, value, upper(replace(unit,' ','')) AS unit FROM lab_export),
rec AS (SELECT patient_id, upper(replace(test_code,' ','')) AS test_code, taken_on, value, upper(replace(unit,' ','')) AS unit FROM record_export)
SELECT 'record' AS missing_from, m.* FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m
UNION ALL SELECT 'lab', m.* FROM (SELECT * FROM rec EXCEPT ALL SELECT * FROM lab) AS m;
```
```sql
-- probe: treats an empty or all-space unit as blank (NULL)
WITH lab AS (SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, NULLIF(upper(trim(unit)),'') AS unit FROM lab_export),
rec AS (SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, NULLIF(upper(trim(unit)),'') AS unit FROM record_export)
SELECT 'record' AS missing_from, m.* FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m
UNION ALL SELECT 'lab', m.* FROM (SELECT * FROM rec EXCEPT ALL SELECT * FROM lab) AS m;
```

Fix: append to `tests/06-units-typed-differently.sql`. After the fix both probes fail `06-units-typed-differently`. **Changes test 06's expected output** (four more rows: each new result is missing once from each side).

```sql
-- lab_export
    (6, 1530, 'GLU', '2025-08-05', 5.0, 'mmol/L'),
    (7, 1531, 'INR', '2025-08-05', 2.2, NULL)
-- record_export
    (7, 1530, 'GLU', '2025-08-05', 5.0, 'mmol / L'),
    (8, 1531, 'INR', '2025-08-05', 2.2, '')
```

A third probe, rounding `value` to 1 decimal place before comparing, also passes (`zz-value-rounded`). Nobody is likely to write it; the row `5.44` against `5.4` would catch it if wanted.


### 19. [Low] 0064 Top reaction per community: lower-casing the key passes (wrong accepted)

The output is the name "as written in the key". Lower-casing the key passes, because every test key is already lower case. Build line: `✗ …/0064-top-reaction-per-community/traps/zz-lower-key.sql: passes every test.`

```sql
-- probe: lower-cases the reaction key, merging Like and like
WITH totals AS (
    SELECT p.community_id, lower(r.reaction) AS reaction, SUM(r.tally::int) AS total
    FROM posts AS p CROSS JOIN LATERAL jsonb_each_text(p.reactions) AS r(reaction, tally)
    GROUP BY 1, 2 HAVING SUM(r.tally::int) > 0),
ranked AS (SELECT community_id, reaction, total, RANK() OVER (PARTITION BY community_id ORDER BY total DESC) AS rnk FROM totals)
SELECT c.community_id, c.name, rk.reaction, rk.total
FROM ranked AS rk JOIN communities AS c ON c.community_id = rk.community_id
WHERE rk.rnk = 1 ORDER BY c.community_id, rk.reaction;
```

Fix (not run): either drop "as written in the key" and add the data note "Keys are always lower case", or add a post such as `{"Like": 3, "like": 2}` to `tests/08-small-communities.sql`, which changes that test's expected output. The wording change is smaller.


### 20. [Low] 0088 Survey answer rates: treating 0 or words like "none" as a skip passes (wrong accepted)

The statement says any number is an answer and only empty or all-space strings are skips. No test has the number 0, or a text answer such as `"none"` or `"n/a"`, so over-eager skip rules pass.

Evidence (both pass every test):
```sql
-- Treats a 0 answer as a skip.
SELECT a.key AS question, COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE btrim(a.value) NOT IN ('', '0')) AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE btrim(a.value) NOT IN ('', '0')) / COUNT(*), 1) AS answer_rate
FROM survey_responses r CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;
```
```sql
-- Treats the words null, n/a, none and a lone dash as skips.
SELECT a.key AS question, COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE lower(btrim(a.value)) NOT IN ('', 'null', 'n/a', 'none', '-')) AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE lower(btrim(a.value)) NOT IN ('', 'null', 'n/a', 'none', '-')) / COUNT(*), 1) AS answer_rate
FROM survey_responses r CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;
```
Build lines: `✗ …/0088-survey-answer-rates/traps/zz-falsy.sql: passes every test.` and `✗ …/traps/zz-string-null.sql: passes every test.`

Fix: add one row to `tests/03-empty-and-space-strings.sql`:
```sql
    (36, 5205, 3, '2025-11-06 15:00:00', '{"delivery_rating": 0, "packaging_rating": 1, "heard_from": "none", "would_recommend": false, "comments": "null"}'),
```
Changes test 03's expected counts. Optional wording: "An answer can be a number, a string or a boolean; `true` and `false` are both answers." → add "and so is `0`".

### 21. [Low] 0061 Kill feed from match log: a loose clock and any-case keywords pass (wrong accepted, no data can show it today)

A pattern that takes anything in square brackets as the clock, and matches ` eliminated `, ` with ` and `assist` in any case, passes every test. The statement's kill-line shape is stricter, but no ignored line in any test differs only in those ways. Build line: `✗ …/0061-kill-feed-from-match-log/traps/zz-loose-clock.sql: passes every test.`

```sql
-- probe: the clock can be anything in square brackets, and keywords match in any case
WITH kills AS (
    SELECT l.match_id, lower(r.m[1]) AS killer, lower(r.m[2]) AS victim, lower(r.m[3]) AS assister
    FROM match_log l CROSS JOIN LATERAL regexp_match(l.line, '^\[[^\]]*\] (\w+) eliminated (\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \(assist: (\w+)\))?$', 'i') AS r(m)
    WHERE r.m IS NOT NULL),
credits AS (
    SELECT match_id, killer AS handle, 1 AS kill, 0 AS assist, 0 AS death FROM kills WHERE killer <> victim
    UNION ALL SELECT match_id, assister, 0, 1, 0 FROM kills WHERE assister IS NOT NULL
    UNION ALL SELECT match_id, victim, 0, 0, 1 FROM kills),
board AS (SELECT match_id, handle, SUM(kill) AS kills, SUM(assist) AS assists, SUM(death) AS deaths FROM credits GROUP BY match_id, handle)
SELECT match_id, handle, kills, assists, deaths,
       RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC) AS position
FROM board ORDER BY match_id, position, handle;
```

Fix (not run): optional. Add to `tests/04-cut-off-lines.sql` a line with a broken clock, such as `'[4:5] Moss eliminated Kito'`, in a match that has other kill lines. Expected output unchanged if the line is ignored.


### 22. [Low] 0105 Linear attribution: "one month" instead of 30 days is caught only by the generated test

Looking back one calendar month instead of 30 days is the most likely slip here. The boundary
test (03) puts all its orders in early July, where one month back and 30 days back are the same
moment, so it cannot tell them apart. Only test 09 (a year of generated rows) fails it.

Evidence, `traps/zz-one-month.sql` (the reference with the lower edge changed to
`t.touched_at >= o.ordered_at - INTERVAL '1 month'`):
`zz-one-month fails 09-a-year-of-touches`.

Fix: a new small hidden test (no existing expected output changes). Verified: the probe then
also `fails 90-thirty-days-is-not-a-month`.

```sql
-- name: Thirty days is not a month
-- checks: An order on 15 March looks back 30 days to 13 February, further than one calendar month (15 February): a touch on 14 February counts. An order on 31 July looks back to 1 July, not to 30 June.
INSERT INTO touches VALUES
    (900801, 1801, 'email',  '2025-02-14 09:00:00'),
    (900802, 1802, 'search', '2025-06-30 20:00:00'),
    (900803, 1802, 'social', '2025-07-20 10:00:00');
INSERT INTO orders VALUES
    (80801, 1801, '2025-03-15 12:00:00', 50.00),
    (80802, 1802, '2025-07-31 12:00:00', 64.00);
```

Keep the probe as a trap.

### 23. [Low] 0107 MRR movements: "largest charge of the month" is caught only by the generated test

The statement says a month's MRR is the last charge. Taking the largest charge passes tests 01
to 07, because every hand-written month with two charges has the larger one last.

Evidence, `traps/zz-max-charge.sql` (the reference with
`SELECT viewer_id, month, MAX(amount_pence) AS mrr FROM charges GROUP BY 1, 2` as `viewer_mrr`):
`zz-max-charge fails 08-two-years-of-subscribers`.

Fix: a new small hidden test (no existing expected output changes). Verified: the probe then
also `fails 90-cheaper-plan-later-in-the-month`.

```sql
-- name: A cheaper plan later in the month
-- checks: A viewer charged 1599 early in March who switches to a 599 plan later that month has a March MRR of 599 (the last charge, not the largest), so April shows no contraction.
INSERT INTO subscriptions VALUES
    (800, 81, 'premium', '2025-03-03 09:00:00'),
    (801, 81, 'basic',   '2025-03-25 14:00:00'),
    (802, 82, 'basic',   '2025-03-10 11:00:00');
INSERT INTO payments VALUES
    (98001, 800, '2025-03-03 09:00:00', 1599),
    (98002, 801, '2025-03-25 14:00:00', 599),
    (98003, 801, '2025-04-25 14:00:00', 599),
    (98004, 802, '2025-03-10 11:00:00', 599),
    (98005, 802, '2025-04-10 11:00:00', 599);
```

Keep the probe as a trap.

### 24. [Low] 0095 Conversion by variant: first exposure over every experiment is caught only by the generated test

A learner who filters the experiment when picking the variant, but takes the user's earliest
exposure over all experiments, counts purchases made before the user ever saw the upgrade page.
Tests 01 to 06 pass; only test 07 (1,200 generated users) fails.

Evidence, `traps/zz-first-exposure-any-experiment.sql` (the reference, with
`SELECT user_id, MIN(exposed_at) FROM experiment_exposures GROUP BY user_id` joined in as the
first exposure): `zz-first-exposure-any-experiment fails 07-larger-dataset`.

Fix: a new small hidden test (no existing expected output changes). Verified: the probe then
also `fails 90-seen-another-experiment-first`.

```sql
-- name: Seen another experiment first
-- checks: A user shown search_bar_redesign on 1 June who bought on 2 June and first saw the upgrade page on 3 June has not converted: the first exposure that matters is the first to upgrade_page_annual.
INSERT INTO experiment_exposures VALUES
    (801, 81, 'search_bar_redesign', 'control',      '2025-06-01 08:00:00'),
    (802, 81, 'upgrade_page_annual', 'annual_first', '2025-06-03 08:00:00'),
    (803, 82, 'upgrade_page_annual', 'annual_first', '2025-06-03 09:00:00'),
    (804, 83, 'upgrade_page_annual', 'control',      '2025-06-03 10:00:00');
INSERT INTO events VALUES
    (801, 81, 'upgrade_purchase', '2025-06-02 12:00:00'),
    (802, 82, 'upgrade_purchase', '2025-06-04 12:00:00');
```

Keep the probe as a trap.

### 25. [Low] 0081 Card spend year on year: a 0.00 purchase breaks the reference and splits the alts (two readings; the known lead)

The schema allows `amount = 0.00`. If a 2024 month's only card purchases are 0.00, the reference stops with "division by zero" (the statement says growth is blank when last year's spend is 0). If a 2025 month's only purchase is 0.00, the reference gives it a row and the two alts that filter `spend > 0` don't. No test has such a row, so nothing fails today.

Evidence: scratch test `_w18-b/p2/_confirmed/0081-test-zero-purchase.sql` (a 0.00 purchase in March 2024 and in May 2025).
Build line: `✗ …/0081-card-spend-year-on-year/solution.sql: fails on …/tests/09-zz-zero-purchase.sql: division by zero`

Fix (smallest): a data note in the statement. After "A month's **spend** is the total `amount` of its card purchases." add "Every amount is more than 0." No test changes. (The sturdier fix, `NULLIF(prev.spend, 0)` in the reference and a test with a 0.00 row, needs a decision on whether a 0.00 purchase gives a 2025 month a row.)

### 26. [Low] 0089 Bin location codes: "two digits" is undefined past 99 (two readings)

The line "aisles and bins are numbered 1 to 99" was dropped. For bin 100 the reference (`lpad`) prints `B10`, cutting a digit, and `alt/array-of-pieces.sql` (`to_char … FM00`) prints `B##`. A learner's `CASE WHEN num < 10 THEN '0' …` would print `B100`. Three answers, none tested; the data never goes above 99.

Evidence: scratch test `_w18-b/p2/_confirmed/0089-test-three-digits.sql` (`(3, 2, 'bin', 100)`).
Build line: `✗ …/0089-bin-location-codes/alt/array-of-pieces.sql: fails …/tests/09-zz-three-digits.sql: Right number of rows, but 1 expected row is missing and 1 row is not expected.`

Fix: statement, "Aisle and bin numbers are written as two digits (`A07`, `B04`)" → "Aisle and bin numbers run from 1 to 99 and are written as two digits (`A07`, `B04`)". No test changes.

### 27. [Low] 0072 Headcount by level with subtotals: grand total when nobody is current (two readings, untested)

The statement says there is "one grand total" row and also "No row has a headcount of 0". If nobody is current (empty table, or everyone has left), these disagree: the reference (`GROUP BY ROLLUP` on no rows) returns one grand-total row with 0, while a three-part `UNION ALL` answer can return nothing. No test has that case, so both pass today.

Evidence: `alt/zz-no-zero-total.sql` (a `UNION ALL` answer whose grand-total part has `HAVING COUNT(*) > 0`) passes all 8 tests: `✓ 0072 … 8 tests · 6 traps caught · 4 alt`. The empty case itself was not run, because any test for it would have to pick a side first.

Fix: wording only. Old: "one grand total: `department_id` blank, …, covering everyone who still works here." New: add "At least one person always still works here." Do not add an empty test. Expected output: unchanged.

### 28. [Low] 0101 Order totals at the price in force: "one row per order" for an order with no lines (two readings, tests agree)

The statement ends "One row per order". The reference uses inner joins, so an order with no
`order_items` rows would get no row. A learner who keeps every order with a LEFT JOIN would
return it with a total of 0 (or NULL). No test has such an order, so both pass today.

Evidence, `alt/zz-left-join-orders.sql` (LEFT JOINs from `orders`, `COALESCE(SUM(…), 0)`): passes
every test (`0101 … 3 alt`, no error).

Fix, statement only (no test change): in the data paragraph, old "Every order line falls inside
exactly one period of its product." → new "Every order has at least one line, and every line
falls inside exactly one period of its product."

### 29. [Low] 0099 Orders by value band: "whatever its amount" and negative amounts (wording, tests agree)

"Every order counts, whatever its amount" reads as if any amount must land in a band. The schema
allows a negative `amount`, and the reference would put one in no band at all. No test has an
amount below 2.50, so nothing breaks today. Not run: there is no second query to compare, only a
missing data fact.

Fix, statement only: old "Every order counts, whatever its amount." → new "Every order counts,
however large; amounts are never negative."

### 30. [Low] 0071 Missing cheque number ranges: explanation quotes the old example

`explanation.md`, Common mistakes: "from 205 to 209 is a step of 4, but only three numbers (206, 207, 208) are missing". The new statement's example is 41, 42, 44, 45, 45, 49. The sentence is still true on its own and close to the sample (100205 → 100209), so no verdict is affected.

Fix: "from 45 to 49 is a step of 4, but only three numbers (46, 47, 48) are missing". Not a grader change.

### 31. [Low] 0080 Tiered volume discount: explanation quotes the old example

`explanation.md`, Common mistakes: "a 120-unit line would get 15% off all 120 units" and "A line of exactly 10 units then gets no discount on its tenth unit". Both describe the sample's tiers (10 / 50 / 100), not the statement's example (4% on 20 to 59, 10% from 60; 80 units). Both are correct for the sample.

Fix (optional): "with the sample's tiers, a 120-unit line would get 15% off all 120 units". Or use the statement's numbers: "the 80-unit line would get 10% off all 80 units (20.00, not 9.25)". Not a grader change.

## Notes that are not findings

- Mistakes caught only by the generated test, not by the hand-written test that names the rule (all caught today; one hand-written row each would give the learner a small, readable diff): 0068 final order without the `parcel_id` tie-break; 0082 counting distinct viewers; 0083 first order by lowest `order_id`; 0086 matching assessments by patient instead of `referral_id` (test 02 is meant to catch it and does not); 0093 longest spell judged by its full length including days outside 2025.
- 0090: the rounding rule can never change an answer on whole-millisecond data, so an unrounded query passes. Harmless.
- 0097: rounding to 9 or more places passes inside the 1e-9 tolerance. Harmless.
- 0101: a query that ignores `valid_from` and takes the first period ending after the order passes, and is correct under the stated guarantee (every line falls in exactly one period).
- The matrix line "N problems built" counts problems without errors, not problems scanned.

## Probes that were caught (no finding), 0055 to 0067

- 0056: no `scan_id` tie-break, and the tie given to the higher id: both fail `05-same-moment-scans`.
- 0057: no `signup_id` tie-break fails 06; removing from the last `+` fails 03; lower-casing only the part before the `@` fails 01, 02, 07.
- 0058: "unsubscribed strictly after 1 July" fails 06.
- 0059: tie-break by `full_name` fails 02 and 08.
- 0060: season by `ended_at`, and "any part of the session in the season": both fail `05-season-boundaries`.
- 0061: any text as the weapon, and a weapon of at most two words: both fail.
- 0062: wait measured to 1 October instead of the cut-off fails 04. A share worked out with `AVG` and waits compared as intervals passes as an alt.
- 0064: order by `community_id` only, and by community name: both fail.
- 0065: wards taken from `stays` instead of `wards` fails 04 and 10.
- 0066: empty text instead of NULL fails 01, 02, 06; order by name fails every test.
- 0067: a float8 share cast to numeric and rounded passes as an alt.
- Probes for 0068 to 0107 are listed in the part notes kept in the scratch folders and in the findings above.

## Clean

- 0056: clean
- 0065: clean
- 0068: clean
- 0069: clean (one row always; the missing row-order sentence is fine)
- 0073: clean
- 0074: clean
- 0075: clean
- 0076: clean
- 0078: clean
- 0083: clean
- 0085: clean
- 0087: clean
- 0090: clean
- 0091: clean
- 0092: clean
- 0093: clean
- 0094: clean (worked example correct)
- 0096: clean
- 0097: clean (lead closed, see Summary)
- 0102: clean
- 0103: clean (halves-up is tested; two fair orders of the interest formula pass)
- 0104: clean
- 0106: clean

Problems with findings above, otherwise clean: 0055, 0057, 0058, 0059, 0060, 0061, 0062, 0063, 0064, 0066, 0067, 0070, 0071, 0072, 0077, 0079, 0080, 0081, 0082, 0084, 0086, 0088, 0089, 0095, 0098, 0099, 0100, 0101, 0105, 0107.

Model: `claude-fable-5-2`

# Chunk 19, hunt E: problems 0057 to 0070

Run: `npm run -s hunt:traps -- --only 0057,0058,0059,0060,0061,0062,0063,0064,0065,0066,0067,0068,0069,0070`
→ `243 candidates in 14 problems: 164 caught, 79 holes (0 order-only), 0 errors`.
Candidates are in `_hunt/<NNNN-slug>/`.

Of the 79 that pass: **16 real** (5 Medium, 11 Low), 14 correct, 32 untestable (wrong only on rows
the domain conventions rule out, clock-dependent, or saved by how Postgres sorts), 9 far-fetched,
8 in the two settled classes. No High.

Every proposed test below was checked in a scratch copy of the problems (outside the repo) with
`--problems`: the reference and every `alt/` pass it, and it catches the candidates named. All are
**new** test files with plain `INSERT … VALUES` rows; no existing expected output changes. Seven
new tests close all 16.

## Summary

| Problem | Candidates | Caught | Holes | Errors |
|---|---|---|---|---|
| 0057 unique-newsletter-subscribers | 18 | 15 | 3 | 0 |
| 0058 win-back-offer-eligibility | 18 | 15 | 3 | 0 |
| 0059 drivers-with-a-perfect-month | 16 | 13 | 3 | 0 |
| 0060 pc-and-console-not-mobile | 18 | 15 | 3 | 0 |
| 0061 kill-feed-from-match-log | 20 | 8 | 12 | 0 |
| 0062 healthy-moderation-record | 20 | 15 | 5 | 0 |
| 0063 reconcile-lab-result-exports | 20 | 12 | 8 | 0 |
| 0064 top-reaction-per-community | 17 | 11 | 6 | 0 |
| 0065 ward-occupancy-at-shift-change | 17 | 10 | 7 | 0 |
| 0066 cast-list-in-billing-order | 15 | 10 | 5 | 0 |
| 0067 card-spend-share-by-category | 19 | 9 | 10 | 0 |
| 0068 parcels-that-fit-on-the-first-van | 15 | 9 | 6 | 0 |
| 0069 runner-up-daily-active-count | 14 | 9 | 5 | 0 |
| 0070 every-clinic-every-visit-type | 16 | 13 | 3 | 0 |
| **Total** | **243** | **164** | **79** | **0** |

## Real holes

### E-1 to E-7. 0061: seven loose kill-line patterns — real, 3 Medium and 4 Low

All seven are the reference query with one change to the pattern (full files in
`_hunt/0061-kill-feed-from-match-log/`):

```sql
WITH kills AS (
    SELECT l.match_id, lower(r.m[1]) AS killer, lower(r.m[2]) AS victim, lower(r.m[3]) AS assister
    FROM match_log l
    CROSS JOIN LATERAL regexp_match(l.line, '<PATTERN>') AS r(m)
    WHERE r.m IS NOT NULL
),
credits AS (
    SELECT match_id, killer AS handle, 1 AS kill, 0 AS assist, 0 AS death FROM kills WHERE killer <> victim
    UNION ALL
    SELECT match_id, assister, 0, 1, 0 FROM kills WHERE assister IS NOT NULL
    UNION ALL
    SELECT match_id, victim, 0, 0, 1 FROM kills
),
board AS (
    SELECT match_id, handle, SUM(kill) AS kills, SUM(assist) AS assists, SUM(death) AS deaths
    FROM credits GROUP BY match_id, handle
)
SELECT match_id, handle, kills, assists, deaths,
       RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC) AS position
FROM board
ORDER BY match_id, position, handle;
```

| Id | Candidate | `<PATTERN>` | Severity |
|---|---|---|---|
| E-1 | `handles-non-space` | `^\[\d\d:\d\d\] (\S+) eliminated (\S+)(?: with [a-z]+(?: [a-z]+)*)?(?: \(assist: (\w+)\))?$` | Medium |
| E-2 | `killer-non-space` | `^\[\d\d:\d\d\] ([^ ]+) eliminated (\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \(assist: (\w+)\))?$` | Medium |
| E-3 | `weapon-letters-and-spaces` | `^\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [a-z ]+)?(?: \(assist: (\w+)\))?$` | Medium |
| E-4 | `weapon-may-be-empty` | `^\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [a-z ]*)?(?: \(assist: (\w+)\))?$` | Low |
| E-5 | `weapon-not-paren` | `^\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [^()]+?)?(?: \(assist: (\w+)\))?$` | Low |
| E-6 | `trailing-space-allowed` | `^\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \(assist: (\w+)\))?\s*$` | Low |
| E-7 | `no-start-anchor` | `\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \(assist: (\w+)\))?$` | Low |

Wrong: "Handles are letters, digits and underscores"; "a weapon of one or more lower-case words";
a kill line is "the **whole line**"; "Every other line is ignored: … chat lines (`[mm:ss] handle:
message`, whose message can mention eliminations too), and lines the logger cut off part-way."

- E-1, E-2: `\S+` / `[^ ]+` for a handle is the commonest shortcut. A chat line whose message
  starts with "eliminated" (`[00:50] Moss: eliminated Kito`) then reads as a kill by `moss:`.
  Every chat line in the tests has a word between the colon and "eliminated".
- E-3 to E-6: a line cut off just after a space still matches (`… with frost `, `… with `,
  `… eliminated Vex_7 `). Test 04 cuts lines only inside a word (`wi`, `wit`, `elimin`, `Mo`).
  `[a-z ]+` is the obvious way to write "one or more lower-case words".
- E-7: with no `^`, a chat line that quotes a whole log line matches from the quoted clock on.

**Fix (all seven)**: new `tests/10-near-miss-lines.sql`. All lines are legal by `gaming.md`
(chat is `<handle>: <message>`, any message; "lines the logger cut off").

```sql
-- name: Lines that are nearly kill lines
-- checks: A chat line that starts with "eliminated", a chat line quoting a whole kill line, and lines cut off just after a space (after the victim, after "with", inside the weapon) are all ignored.
INSERT INTO match_log VALUES
    (801001, 1, '[00:00] match start'),
    (801001, 2, '[00:35] Kito eliminated Moss with bow'),
    (801001, 3, '[00:50] Moss: eliminated Kito'),
    (801001, 4, '[01:20] Vex_7 eliminated Kito with frost '),
    (801001, 5, '[01:45] Vex_7 eliminated Kito with '),
    (801001, 6, '[02:10] Moss eliminated Vex_7 '),
    (801001, 7, '[02:30] Kito: [00:35] Kito eliminated Moss with bow'),
    (801001, 8, '[03:05] Moss eliminated Kito (assist: Vex_7)'),
    (801001, 9, '[04:00] match end');
```

Reference: `kito 1, 0, 1` and `moss 1, 0, 1` (both position 1), `vex_7 0, 1, 0` (position 3).
E-1/E-2 add a player `moss:`; E-3/E-4/E-5 give `vex_7` kills from lines 4 and/or 5; E-6 counts
lines 4 and 6; E-7 counts line 7 as a second kill for `kito`.

### E-8, E-9. 0070 `end-inclusive`, `start-strictly-after` — real, Medium and Low (rests on the domain)

```sql
-- end-inclusive
SELECT c.clinic_id, v.visit_type AS visit_type, COUNT(a.appointment_id) AS completed_visits
FROM clinics c CROSS JOIN visit_types v
LEFT JOIN appointments a ON a.clinic_id = c.clinic_id AND a.visit_type = v.visit_type AND a.status = 'completed'
     AND a.scheduled_at >= '2025-03-01' AND a.scheduled_at <= '2025-04-01'
WHERE v.is_active
GROUP BY c.clinic_id, v.visit_type;

-- start-strictly-after
SELECT c.clinic_id, v.visit_type AS visit_type, COUNT(a.appointment_id) AS completed_visits
FROM clinics c CROSS JOIN visit_types v
LEFT JOIN appointments a ON a.clinic_id = c.clinic_id AND a.visit_type = v.visit_type AND a.status = 'completed'
     AND a.scheduled_at > '2025-03-01' AND a.scheduled_at < '2025-04-01'
WHERE v.is_active
GROUP BY c.clinic_id, v.visit_type;
```

Wrong: "from 00:00 on 1 March 2025 up to, but not including, 00:00 on 1 April 2025". The first is
the common `BETWEEN '2025-03-01' AND '2025-04-01'` slip (the same class as 0044's A-H4). Test 02's
edge rows are at 07:00 on 1 March and 07:00 on 1 April; none is at midnight. The sister problems
0060 and 0067 do test the exact instant.

**Fix**: new `tests/07-midnight-edges.sql`:

```sql
-- name: Midnight at each end of March
-- checks: A visit at exactly 00:00 on 1 March counts; one at exactly 00:00 on 1 April does not.
INSERT INTO clinics VALUES
    (4, 'Riverside', 'Kestwick');
INSERT INTO visit_types VALUES
    ('gp_checkup',     'GP check-up',   true),
    ('physio_session', 'Physiotherapy', true);
INSERT INTO appointments VALUES
    (5601, 1600, 4, 'gp_checkup',     'completed', '2025-03-01 00:00:00'),
    (5602, 1601, 4, 'gp_checkup',     'completed', '2025-04-01 00:00:00'),
    (5603, 1602, 4, 'physio_session', 'completed', '2025-03-15 10:00:00');
```

Reference: `gp_checkup 1`, `physio_session 1`. `end-inclusive` gives gp 2; `start-strictly-after`
gives gp 0. **Domain call**: `healthcare.md` says appointments "start on the quarter hour" and
that, unlike stays, they don't run round the clock. If a midnight appointment is not legal data,
both become untestable: skip.

### E-10, E-11. 0065 `days-from-admission-dates`, `shifts-from-stays-days` — real, Medium and Low

```sql
-- days-from-admission-dates
WITH days AS (
    SELECT admitted_at::date AS day FROM stays UNION SELECT discharged_at::date FROM stays WHERE discharged_at IS NOT NULL),
shift_changes AS (
    SELECT days.day + h.t AS shift_at FROM days CROSS JOIN report_period p CROSS JOIN (VALUES (time '07:00'), (time '15:00'), (time '23:00')) AS h(t)
    WHERE days.day BETWEEN p.first_day AND p.last_day)
SELECT w.ward_id, c.shift_at, COUNT(s.stay_id) AS patients
FROM wards w CROSS JOIN shift_changes c
LEFT JOIN stays s ON s.ward_id = w.ward_id AND s.admitted_at <= c.shift_at AND (s.discharged_at > c.shift_at OR s.discharged_at IS NULL)
GROUP BY w.ward_id, c.shift_at;

-- shifts-from-stays-days
WITH days AS (
    SELECT DISTINCT d::date AS day
    FROM stays s CROSS JOIN report_period p
    CROSS JOIN generate_series(s.admitted_at::date, COALESCE(s.discharged_at::date, p.last_day), interval '1 day') AS d
    WHERE d::date BETWEEN p.first_day AND p.last_day),
shift_changes AS (
    SELECT days.day + h.t AS shift_at FROM days CROSS JOIN (VALUES (time '07:00'), (time '15:00'), (time '23:00')) AS h(t))
SELECT w.ward_id, c.shift_at, COUNT(s.stay_id) AS patients
FROM wards w CROSS JOIN shift_changes c
LEFT JOIN stays s ON s.ward_id = w.ward_id AND s.admitted_at <= c.shift_at AND (s.discharged_at > c.shift_at OR s.discharged_at IS NULL)
GROUP BY w.ward_id, c.shift_at;
```

Wrong: "One row per ward in `wards` per shift change in the period, with 0 when nobody was on the
ward". Taking the calendar from the facts is the classic gap mistake; test 04 covers it for wards
(a ward with no stays) but no test has a **day** of the period on which nobody was admitted or
discharged (every period is one to three days, the generated month included).

**Fix (both)**: new `tests/11-a-quiet-day.sql`:

```sql
-- name: A day with nobody in the unit
-- checks: The middle day of the period has no patients, admissions or discharges on any ward, and still gets its three shift changes per ward, all 0.
INSERT INTO wards VALUES
    (10, 'Larch'),
    (11, 'Rowan');
INSERT INTO stays VALUES
    (21001, 1901, 10, '2025-04-06 14:00:00', '2025-04-07 16:30:00'),
    (21002, 1902, 11, '2025-04-07 09:15:00', '2025-04-07 20:00:00'),
    (21003, 1903, 10, '2025-04-09 08:00:00', NULL),
    (21004, 1904, 11, '2025-04-09 13:45:00', '2025-04-10 10:00:00');
INSERT INTO report_period VALUES
    ('2025-04-07', '2025-04-09');
```

Reference: 18 rows (Larch 1, 1, 0 / 0, 0, 0 / 0, 1, 1; Rowan 0, 1, 0 / 0, 0, 0 / 0, 1, 1). Both
candidates return 12 rows, with 8 April missing.

### E-12, E-13. 0063 `copies-numbered-per-test`, `value-rounded` — real, Low

```sql
-- copies-numbered-per-test
WITH lab AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit FROM lab_export),
rec AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit FROM record_export),
lab_n AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY patient_id, test_code, taken_on ORDER BY value, unit) AS copy_no FROM lab),
rec_n AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY patient_id, test_code, taken_on ORDER BY value, unit) AS copy_no FROM rec)
SELECT 'record' AS missing_from, l.patient_id, l.test_code, l.taken_on, l.value, l.unit
FROM lab_n l
WHERE NOT EXISTS (SELECT 1 FROM rec_n r WHERE r.patient_id = l.patient_id AND r.test_code = l.test_code AND r.taken_on = l.taken_on
                  AND r.value IS NOT DISTINCT FROM l.value AND r.unit IS NOT DISTINCT FROM l.unit AND r.copy_no = l.copy_no)
UNION ALL
SELECT 'lab', r.patient_id, r.test_code, r.taken_on, r.value, r.unit
FROM rec_n r
WHERE NOT EXISTS (SELECT 1 FROM lab_n l WHERE l.patient_id = r.patient_id AND l.test_code = r.test_code AND l.taken_on = r.taken_on
                  AND l.value IS NOT DISTINCT FROM r.value AND l.unit IS NOT DISTINCT FROM r.unit AND l.copy_no = r.copy_no);

-- value-rounded (chunk 18 seed)
WITH lab AS (SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, round(value, 1) AS value, upper(trim(unit)) AS unit FROM lab_export),
rec AS (SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, round(value, 1) AS value, upper(trim(unit)) AS unit FROM record_export)
SELECT 'record' AS missing_from, m.* FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m
UNION ALL
SELECT 'lab', m.* FROM (SELECT * FROM rec EXCEPT ALL SELECT * FROM lab) AS m;
```

Wrong: "copies are matched one for one" is per **result** (all five values), and "Lines that
differ in any of the five, even only in `value`, hold different results." The first is
`alt/numbered-copies.sql` with the copy number taken per patient, test and day: when a patient
has two different values on one day in one export and only the second in the other, the shared
value gets copy 2 on one side and copy 1 on the other and is reported both ways. No test has
that shape (test 01's two INR values are on both sides). The second is the seed: a learner who
reads "`5.40` and `5.4` match" as "round the value" (chunk 18 called it unlikely; one row covers
it).

**Fix (both)**: new `tests/11-two-values-one-day.sql`:

```sql
-- name: Two values for one test on one day
-- checks: A patient has two INR values on one day in the lab export and only the second in the record export: just the first is missing. 5.44 and 5.4 are different values.
INSERT INTO lab_export VALUES
    (1, 1901, 'INR', '2025-11-17', 2.4,  NULL),
    (2, 1901, 'INR', '2025-11-17', 2.6,  NULL),
    (3, 1908, 'GLU', '2025-11-17', 5.44, 'mmol/L'),
    (4, 1915, 'TSH', '2025-11-18', 1.8,  'mU/L');
INSERT INTO record_export VALUES
    (1, 1901, 'inr', '2025-11-17', 2.6,  NULL),
    (2, 1908, 'glu', '2025-11-17', 5.4,  'MMOL/L'),
    (3, 1915, 'tsh', '2025-11-18', 1.8,  'MU/L');
```

Reference: `record, 1901, INR, 2.4, NULL`; `record, 1908, GLU, 5.44, MMOL/L`; `lab, 1908, GLU,
5.4, MMOL/L`. E-12 adds INR 2.6 once each way; E-13 loses both GLU rows.

### E-14. 0060 `mobile-must-end-in-season` — real, Low

```sql
SELECT p.player_id, p.handle
FROM players p
WHERE p.player_id IN (SELECT player_id FROM sessions WHERE platform = 'pc' AND started_at >= '2025-07-01' AND started_at < '2025-10-01')
  AND p.player_id IN (SELECT player_id FROM sessions WHERE platform = 'console' AND started_at >= '2025-07-01' AND started_at < '2025-10-01')
  AND p.player_id NOT IN (SELECT player_id FROM sessions WHERE platform = 'mobile' AND player_id IS NOT NULL AND started_at >= '2025-07-01' AND ended_at < '2025-10-01');
```

Wrong: "A session belongs to the season it **started** in, even if it ended later." Test 05 has
sessions that straddle each end of the season, but only PC and console ones, so the rule is never
checked on the mobile side. A query that uses `ended_at` on all three lists is caught; one that
slips only on the mobile list passes.

**Fix**: new `tests/09-mobile-over-the-season-end.sql`:

```sql
-- name: Mobile sessions across the season's edges
-- checks: A mobile session that starts at 23:50 on 30 September and ends in October is in the season and rules the player out; one that starts on 30 June and ends in July is not.
INSERT INTO players VALUES
    (3701, 'tarnfinch'),
    (3702, 'wickerjay');

INSERT INTO sessions VALUES
    (57001, 3701, 'pc',      '2025-08-05 19:00:00', '2025-08-05 20:15:00'),
    (57002, 3701, 'console', '2025-08-12 20:30:00', '2025-08-12 21:45:00'),
    (57003, 3701, 'mobile',  '2025-09-30 23:50:00', '2025-10-01 00:20:00'),
    (57004, 3702, 'pc',      '2025-07-09 18:10:00', '2025-07-09 19:30:00'),
    (57005, 3702, 'console', '2025-09-14 21:00:00', '2025-09-14 22:20:00'),
    (57006, 3702, 'mobile',  '2025-06-30 23:45:00', '2025-07-01 00:30:00');
```

Reference: `3702, wickerjay`. The candidate also returns 3701.

### E-15. 0057 `tag-letters-dots-only` — real, Low

```sql
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at,
           regexp_replace(lower(btrim(email)), '\+[a-z0-9+]*@', '@') AS subscriber
    FROM newsletter_signups WHERE btrim(email) <> ''),
first_signup AS (
    SELECT DISTINCT ON (subscriber) subscriber, source FROM cleaned ORDER BY subscriber, signed_up_at, signup_id)
SELECT source, COUNT(*) AS subscribers FROM first_signup GROUP BY source;
```

Wrong: "remove **everything** from the first `+` up to, but not including, the `@`". Every tag in
the tests (the generator's included) is letters, digits and `+` only, so a pattern that lists
what a tag may hold passes. (`\+\w*@` is caught only because of test 03's second `+`.)

**Fix**: new `tests/09-tags-with-punctuation.sql`:

```sql
-- name: Tags with dots, digits and hyphens
-- checks: Everything from the first + up to the @ goes, whatever the tag holds: a dot, a hyphen, an underscore or digits.
INSERT INTO newsletter_signups VALUES
    (1, 'ana@leafmail.example',                 'footer',   '2025-11-03 09:00:00'),
    (2, 'ana+spring.sale@leafmail.example',     'quiz',     '2025-11-04 10:00:00'),
    (3, 'Ana+black-friday_25@leafmail.example', 'popup',    '2025-11-05 11:00:00'),
    (4, 'ben+2025@post.example',                'checkout', '2025-11-05 12:00:00'),
    (5, 'ben@post.example',                     'popup',    '2025-11-06 08:30:00');
```

Reference: `footer 1`, `checkout 1`. The candidate adds `quiz 1` and `popup 1`.

### E-16. 0067 `share-float-half-even` — real, Low

```sql
SELECT merchant_category AS merchant_category, SUM(amount) AS spend,
       (ROUND((100 * SUM(amount) / SUM(SUM(amount)) OVER ())::float8 * 10) / 10)::numeric AS share_pct
FROM transactions
WHERE direction = 'debit' AND merchant_category IS NOT NULL AND posted_at >= '2025-10-01' AND posted_at < '2025-11-01'
GROUP BY 1
ORDER BY spend DESC, merchant_category;
```

Wrong: "rounded to 1 decimal place". `ROUND` on a float rounds a tie to the even digit, so an
exact 12.25 becomes 12.2. It is the workaround people reach for when `ROUND(float8, 1)` errors.
No test has a share that is exactly `x.x5` (chunk 18's float-cast-to-numeric alt is fine and
still passes the new test).

**Fix**: new `tests/09-a-share-ending-in-5.sql`:

```sql
-- name: A share that ends in 5
-- checks: 98.00 of 800.00 is exactly 12.25%, which rounds to 12.3; rounding through a float gives 12.2.
INSERT INTO transactions VALUES
    (70801, 5081, 'debit',  98.00, '2025-10-06 12:10:00', 'groceries', 'Harlow Fresh Market'),
    (70802, 5082, 'debit', 702.00, '2025-10-09 09:00:00', 'travel',    'Bluewing Air');
```

Reference: `travel, 702.00, 87.8`; `groceries, 98.00, 12.3`. The candidate gives groceries 12.2.

## Settled classes (8): no action

| Id | Problem | Candidate | Class |
|---|---|---|---|
| E-17 | 0058 | `window-end-235959` | `<= '2026-04-02 23:59:59'` |
| E-18 | 0059 | `late-by-235959` | `delivered_at <= promised_date + TIME '23:59:59'` (as A-18: the statement's own example is "23:59 on 30 June") |
| E-19 | 0060 | `end-235959` | `<= '2025-09-30 23:59:59'` |
| E-20 | 0062 | `quarter-end-235959` | `<= '2025-09-30 23:59:59'` |
| E-21 | 0065 | `discharge-minus-a-second` | `shift_at BETWEEN admitted_at AND discharged_at - interval '1 second'` |
| E-22 | 0067 | `end-235959` | `<= '2025-10-31 23:59:59'` |
| E-23 | 0070 | `end-235959` | `<= '2025-03-31 23:59:59'` |
| E-24 | 0066 | `no-final-order` | no final `ORDER BY` (chunk 18 B-12; explanation line already recommended) |

## Correct answers (14): no test needed, none worth an alt

| Id | Problem | Candidate | Change from the reference | Why it is right |
|---|---|---|---|---|
| E-25 | 0062 | `five-quick-reports` | `HAVING COUNT(*) FILTER (WHERE quick) >= 5` for `COUNT(*) >= 5` | with the 90% rule, 5 or more reports means 5 or more quick ones, and the reverse |
| E-26 | 0062 | `open-young-counts-quick` | quick test on `COALESCE(resolved_at, cut-off)` | every open quarter report is over 24 hours old at the cut-off |
| E-27 | 0063 | `empty-unit-is-blank` (seed) | `NULLIF(upper(trim(unit)), '')` | `healthcare.md`: "A unit is never an empty string" |
| E-28 | 0063 | `counts-full-join-sentinels` | FULL JOIN of copy counts on `COALESCE(value, -1)`, `COALESCE(unit, '')`, turned back with `NULLIF` | no value is -1 and no unit is empty |
| E-29 | 0064 | `dense-rank` | `DENSE_RANK` for `RANK` | the same for rank 1 |
| E-30 | 0064 | `float-total` | `SUM(r.tally::numeric(10,1))` | 12.0 equals 12 for the grader; harmless |
| E-31 | 0065 | `distinct-patients` | `COUNT(DISTINCT s.patient_id)` | a patient's stays never overlap |
| E-32 | 0065 | `hourly-filtered` | hourly series kept where the hour is 7, 15 or 23 | same shift changes |
| E-33 | 0067 | `order-by-share-then-spend` | `ORDER BY share_pct DESC, spend DESC, merchant_category` | the rounded share never falls when spend rises |
| E-34 | 0068 | `final-order-by-loaded` | `ORDER BY depot_id, loaded_kg` | weights are above 0, so the running total is the loading order |
| E-35 | 0068 | `before-plus-this` | weight on board before the parcel, plus the parcel, `<= 150` | the same running total |
| E-36 | 0069 | `dense-rank-nulls-last` | `DENSE_RANK() OVER (ORDER BY active_users DESC NULLS LAST)`, no NULL filter | a NULL at rank 2 still gives NULL |
| E-37 | 0069 | `distinct-offset-nulls-last` | `DISTINCT … ORDER BY … DESC NULLS LAST LIMIT 1 OFFSET 1` in a scalar subquery, no NULL filter | same reasoning |
| E-38 | 0069 | `not-in-max` | `NOT IN (SELECT MAX(…))` for `<` | the same rows |

## Untestable (32)

Wrong in principle, but the row that would show it is ruled out by `problems/_domains/`, depends
on the clock, or Postgres happens to sort. Recommended: skip all; three optional explanation
lines below. Full SQL is in `_hunt/`. **Each "domain" entry rests on what counts as legal data**:
if a convention is loosened, the entry becomes a real Low with a one-row fix.

| Id | Problem | Candidate | Change from the reference | Why no test |
|---|---|---|---|---|
| E-39 | 0057 | `strip-all-spaces` (seed) | `replace(email, ' ', '')` | `marketing.md`: emails are "possibly padded with spaces"; none inside |
| E-40 | 0057 | `whitespace-class-all` | `regexp_replace(email, '\s', '', 'g')` | same |
| E-41 | 0059 | `undelivered-late-only-if-overdue-today` | still out is late only when `promised_date < CURRENT_DATE` | every date is in the past; clock-dependent |
| E-42 | 0060 | `group-by-handle` | `MIN(player_id)`, `GROUP BY handle` | `gaming.md`: handles are unique |
| E-43 | 0061 | `loose-clock` (seed) | clock `\[[^\]]*\]`, flag `'i'` | the clock is always `[mm:ss]`; a cut-off line loses its end, not its clock; keywords are lower case |
| E-44 | 0061 | `clock-any-digits` | clock `\[\d+:\d+\]` | same |
| E-45 | 0061 | `weapon-word-chars` | weapon words `\w+` | no line type has a capital, digit or underscore after ` with ` |
| E-46 | 0061 | `weapon-any-case` | weapon words `[A-Za-z]+` | same |
| E-47 | 0062 | `order-no-tie-break` | `ORDER BY within_24h_pct DESC` | groups arrive in `community_id` order and the sort keeps ties as they come |
| E-48 | 0063 | `strip-all-spaces` (seed) | `replace(…, ' ', '')` on code and unit | `healthcare.md`: "stray spaces at either end" only |
| E-49 | 0063 | `unit-prefix-ignored` | spaces around the `/` in a unit removed | same |
| E-50 | 0063 | `code-letters-only` | code stripped to letters and digits | codes are letters and digits |
| E-51 | 0064 | `lower-key` (seed) | `lower(r.reaction)` | `social.md`: keys are lower-case reaction names |
| E-52 | 0064 | `trimmed-key` | `lower(btrim(r.reaction))` | same |
| E-53 | 0064 | `six-fixed-keys` | reads `like`, `love`, `laugh`, `wow`, `sad`, `helpful` by name | `social.md` lists exactly these six (the statement doesn't) |
| E-54 | 0064 | `rank-over-name` | ranks within community name | names are unique |
| E-55 | 0065 | `discharge-minus-a-minute` | `BETWEEN admitted_at AND discharged_at - interval '1 minute'` | stays are "recorded to the minute" |
| E-56 | 0065 | `open-stay-ends-now` | `COALESCE(discharged_at, now())` | every period is in the past; clock-dependent |
| E-57 | 0066 | `presorted-subquery` | credits sorted in a subquery, `STRING_AGG` with no `ORDER BY` | the rows do arrive in that order on every dataset tried |
| E-58 | 0066 | `genre-any-case` | `lower(t.genre) = 'drama'` | genres are lower case |
| E-59 | 0066 | `genre-contains-drama` | `t.genre LIKE '%drama%'` | only `drama` of the genre list matches |
| E-60 | 0067 | `account-required` (seed) | `AND account_id IS NOT NULL` | `finance.md`: `account_id` is NULL only for an unmatched incoming payment, never a card purchase |
| E-61 | 0067 | `category-lowered` | `lower(btrim(merchant_category))` | categories are lower snake case |
| E-62 | 0067 | `empty-category-dropped` | `AND merchant_category <> ''` | a category is a name or NULL |
| E-63 | 0067 | `direction-not-credit` | `direction <> 'credit'` | two directions only |
| E-64 | 0067 | `positive-total-only` | `HAVING SUM(amount) > 0` | amounts are 1.00 and up |
| E-65 | 0067 | `order-no-tie-break` | `ORDER BY spend DESC` | groups arrive in category order and the sort keeps ties as they come (passes test 06 reversed too) |
| E-66 | 0068 | `final-order-no-id` | final `ORDER BY depot_id, queued_at` | the window has already sorted by `parcel_id` within a tie |
| E-67 | 0068 | `partition-by-day` | `PARTITION BY depot_id, queued_at::date` | `logistics.md`: the queue is "on one morning" |
| E-68 | 0068 | `time-of-day-order` | `ORDER BY queued_at::time, parcel_id` | same |
| E-69 | 0069 | `positive-counts-only` | `AND active_users > 0` | counts are about 2,000 to 8,000 |
| E-70 | 0069 | `max-as-text` | counts compared as text | same: always four digits |

Optional *Common mistakes* lines (`explanation.md`):

- 0062 (E-47), 0067 (E-65), 0068 (E-66), one line each in the same words: "Leaving the tie-break
  out of the final `ORDER BY` happens to pass, because the rows reach the sort already in that
  order. Only the `ORDER BY` you write fixes the output order, so name every column the statement
  lists."
- 0066 (E-57), to sit with the B-12 line: "Sorting the credits in a subquery and then calling
  `STRING_AGG` without its own `ORDER BY` also happens to work; the order inside an aggregate is
  only guaranteed by the `ORDER BY` inside it."
- 0064 (E-53): nothing to add, unless the statement should say that keys can be any name
  ("Which keys appear varies from post to post" already implies it).

## Far-fetched (9): skip

| Id | Problem | Candidate | Change from the reference | Would need |
|---|---|---|---|---|
| E-71 | 0058 | `window-month-day-any-year` | `to_char(last_order_at, 'MM-DD') BETWEEN '01-02' AND '04-02'` | a last order between January and April 2025 |
| E-72 | 0058 | `order-by-id-as-text` | `ORDER BY c.customer_id::text` | a 5-digit id next to 4-digit ones |
| E-73 | 0059 | `standard-one-day-grace` | a `standard` shipment may arrive one day late | a driver whose only late shipment is a standard one, one day late (in every test such a driver has another late one) |
| E-74 | 0061 | `assist-either-order` | accepts `(assist: …)` before ` with …` | a line with the assist before the weapon, which the logger never writes |
| E-75 | 0062 | `order-pct-then-reports` | `ORDER BY within_24h_pct DESC, reports DESC, c.community_id` | two communities tied on the rounded share where the higher id has more reports |
| E-76 | 0063 | `value-rounded-2dp` | `round(value, 2)` | values with three decimals |
| E-77 | 0066 | `order-id-as-text` | `ORDER BY t.title_id::text` | a 4-digit title id next to 3-digit ones |
| E-78 | 0067 | `share-from-rounded-spend` | shares worked out from spend rounded to whole units | pennies that move a share across a rounding edge |
| E-79 | 0068 | `minute-order` | queue order by `date_trunc('minute', queued_at), parcel_id` | two parcels in one minute, seconds apart, with ids against the queue |

## Clean

No problem is fully clean: each has at least one passing candidate. But 0058, 0059, 0062, 0064,
0066, 0068 and 0069 have **none judged real** (0058: 18 candidates, 0059: 16, 0062: 20, 0064: 17,
0066: 15, 0068: 15, 0069: 14; everything that passes is settled, correct, untestable or
far-fetched).

Caught only by the generated test (no finding; a hand-written row would give a readable diff):
0057 a same-moment tie settled by source name instead of `signup_id` (in test 06 the lower id
is also the alphabetically first source in all three pairs); 0059 two June shipments promised
for the same day counted once, and an early hand-over in May dropped; 0060 a mobile anti-join
with the season test in `WHERE`.

## Group 5 seeds

- 0057 `strip-all-spaces`: still passes (E-39). Untestable under `marketing.md` (padding only);
  chunk 18's fix also changed test 02's output. Leave.
- 0061 `loose-clock`: still passes (E-43). The clock and any-case parts can't be shown by legal
  lines. The neighbouring loose patterns that legal lines **can** show are E-1 to E-7, closed by
  one new test.
- 0063 `strip-all-spaces`: still passes (E-48); untestable under `healthcare.md`.
  `empty-unit-is-blank`: still passes and is now correct (E-27). `value-rounded`: still passes;
  real Low, closed by the E-12 test's `5.44` row (E-13).
- 0064 `lower-key`: still passes (E-51). Untestable under `social.md`; optional data note
  "Keys are always lower case" if the statement should say so.
- 0067 `account-required`: still passes (E-60). Untestable: `finance.md` gives NULL `account_id`
  only to unmatched incoming payments, which is why test 08 shipped without the no-account row.

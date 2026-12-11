Model: `claude-fable-5-2`

# Chunk 19, hunt F: problems 0071 to 0084

Run: `npm run -s hunt:traps -- --only 0071,0072,0073,0074,0075,0076,0077,0078,0079,0080,0081,0082,0083,0084`
→ `218 candidates in 14 problems: 153 caught, 65 holes (0 order-only), 0 errors`.
Candidates are in `_hunt/<NNNN-slug>/`.

Of the 65 that pass: **11 real** (3 Medium, 8 Low), 18 correct, 5 of the settled `23:59:59`
class, 25 untestable (7 of them a missing or short final `ORDER BY`), 6 far-fetched. No High.

Every proposed test below was checked in a scratch copy of the problems (outside the repo) with
`--problems`: the reference and every `alt/` pass it, and it catches the candidates named. The
outputs quoted were printed by running the reference and the candidate on the test. All are
**new** test files with plain `INSERT … VALUES` rows; no existing expected output changes.

## Summary

| Problem | Candidates | Caught | Holes | Errors |
|---|---|---|---|---|
| 0071 missing-cheque-number-ranges | 15 | 9 | 6 | 0 |
| 0072 headcount-by-level-with-subtotals | 16 | 12 | 4 | 0 |
| 0073 orders-beside-first-and-latest | 15 | 12 | 3 | 0 |
| 0074 dm-reply-rate-without-bans | 18 | 12 | 6 | 0 |
| 0075 first-round-pairings-by-seed | 14 | 9 | 5 | 0 |
| 0076 over-budget-three-days-running | 15 | 14 | 1 | 0 |
| 0077 features-that-grew-every-month | 15 | 11 | 4 | 0 |
| 0078 median-from-watch-time-histogram | 13 | 11 | 2 | 0 |
| 0079 applicant-records-to-merge | 18 | 10 | 8 | 0 |
| 0080 tiered-volume-discount | 15 | 10 | 5 | 0 |
| 0081 card-spend-year-on-year | 16 | 8 | 8 | 0 |
| 0082 new-subscriptions-against-same-days-last-year | 16 | 12 | 4 | 0 |
| 0083 new-and-returning-buyers-each-month | 15 | 8 | 7 | 0 |
| 0084 retention-triangle-by-join-month | 17 | 15 | 2 | 0 |
| **Total** | **218** | **153** | **65** | **0** |

## Real holes

### F-1. 0077 `start-exclusive` — real, Medium

```sql
WITH months AS (SELECT generate_series(DATE '2025-01-01', DATE '2025-06-01', INTERVAL '1 month')::date AS month),
monthly AS (
    SELECT feature, date_trunc('month', used_at)::date AS month, COUNT(DISTINCT user_id) AS users
    FROM feature_uses WHERE used_at > DATE '2025-01-01' AND used_at < DATE '2025-07-01' GROUP BY 1, 2
),
grid AS (
    SELECT f.feature, m.month, COALESCE(c.users, 0) AS users
    FROM (SELECT DISTINCT feature FROM monthly) f CROSS JOIN months m
    LEFT JOIN monthly c ON c.feature = f.feature AND c.month = m.month
),
compared AS (SELECT feature, month, users, LAG(users) OVER (PARTITION BY feature ORDER BY month) AS prev_users FROM grid)
SELECT feature, MAX(users) FILTER (WHERE month = DATE '2025-06-01') AS june_users
FROM compared GROUP BY feature
HAVING COUNT(*) FILTER (WHERE users <= prev_users) = 0
ORDER BY june_users DESC, feature;
```

Wrong: "uses **from 00:00 on 1 January 2025**". `>` drops a use at exactly 00:00:00. Test 06 has
two such uses, but losing them changes nothing: January "can be 0", so a smaller January never
breaks growth. It only shows when the lost use makes January look smaller than February.

**Fix**: new `tests/09-first-moment-of-january.sql`:

```sql
-- name: A use at the first moment of January
-- checks: A use at exactly 00:00:00 on 1 January 2025 is January's: templates has one user in January and one in February, so it was flat and did not grow; backlinks, launched in February, did.
INSERT INTO feature_uses VALUES
    (7001, 401, 'templates', '2025-01-01 00:00:00'),
    (7002, 401, 'templates', '2025-02-03 09:15:00'),
    (7003, 401, 'templates', '2025-03-03 09:15:00'),
    (7004, 402, 'templates', '2025-03-07 10:15:00'),
    (7005, 401, 'templates', '2025-04-03 09:15:00'),
    (7006, 402, 'templates', '2025-04-07 10:15:00'),
    (7007, 403, 'templates', '2025-04-11 11:15:00'),
    (7008, 401, 'templates', '2025-05-03 09:15:00'),
    (7009, 402, 'templates', '2025-05-07 10:15:00'),
    (7010, 403, 'templates', '2025-05-11 11:15:00'),
    (7011, 404, 'templates', '2025-05-15 12:15:00'),
    (7012, 401, 'templates', '2025-06-03 09:15:00'),
    (7013, 402, 'templates', '2025-06-07 10:15:00'),
    (7014, 403, 'templates', '2025-06-11 11:15:00'),
    (7015, 404, 'templates', '2025-06-15 12:15:00'),
    (7016, 405, 'templates', '2025-06-19 13:15:00'),
    (7017, 411, 'backlinks', '2025-02-05 13:40:00'),
    (7018, 411, 'backlinks', '2025-03-05 13:40:00'),
    (7019, 412, 'backlinks', '2025-03-09 14:40:00'),
    (7020, 411, 'backlinks', '2025-04-05 13:40:00'),
    (7021, 412, 'backlinks', '2025-04-09 14:40:00'),
    (7022, 413, 'backlinks', '2025-04-13 15:40:00'),
    (7023, 411, 'backlinks', '2025-05-05 13:40:00'),
    (7024, 412, 'backlinks', '2025-05-09 14:40:00'),
    (7025, 413, 'backlinks', '2025-05-13 15:40:00'),
    (7026, 414, 'backlinks', '2025-05-17 16:40:00'),
    (7027, 411, 'backlinks', '2025-06-05 13:40:00'),
    (7028, 412, 'backlinks', '2025-06-09 14:40:00'),
    (7029, 413, 'backlinks', '2025-06-13 15:40:00'),
    (7030, 414, 'backlinks', '2025-06-17 16:40:00'),
    (7031, 415, 'backlinks', '2025-06-21 17:40:00');
```

Monthly users: templates 1, 1, 2, 3, 4, 5; backlinks 0, 1, 2, 3, 4, 5. Reference: `backlinks, 5`.
The candidate also returns `templates, 5` (it sees January as 0).

### F-2. 0079 `match-name-too` — real, Medium

```sql
WITH cleaned AS (
    SELECT applicant_id, created_at, full_name, phone, NULLIF(LOWER(TRIM(email)), '') AS email_key,
           (NULLIF(TRIM(phone), '') IS NOT NULL)::int + (NULLIF(TRIM(cv_url), '') IS NOT NULL)::int
         + (NULLIF(TRIM(portfolio_url), '') IS NOT NULL)::int AS filled
    FROM applicants
),
ranked AS (
    SELECT applicant_id, FIRST_VALUE(applicant_id) OVER w AS kept_id, ROW_NUMBER() OVER w AS rn
    FROM cleaned WHERE email_key IS NOT NULL
    WINDOW w AS (PARTITION BY email_key, LOWER(TRIM(full_name)) ORDER BY filled DESC, created_at, applicant_id)
)
SELECT applicant_id AS removed_id, kept_id FROM ranked WHERE rn > 1 ORDER BY removed_id;
```

Wrong: "**Names** and phones **play no part in matching**." In every test, the generated one
included, records that share an email also share a name (ignoring case), so adding the name to
the match changes nothing. (The phone version, `match-phone-too`, is caught.)

### F-3, F-4. 0079 `email-inner-spaces`, `email-all-whitespace-regex` — real, Low (chunk 18 B-17 seed)

Same query as the reference with the email key changed to:

```sql
-- email-inner-spaces
NULLIF(LOWER(REPLACE(email, ' ', '')), '') AS email_key
-- email-all-whitespace-regex
NULLIF(LOWER(regexp_replace(email, '\s', '', 'g')), '') AS email_key
```

Wrong: "equal after removing spaces **at the start and end**". `REPLACE(email, ' ', '')` is an
ordinary way to "remove the spaces". Still passes: no test has a space inside an email.

**Fix for F-2, F-3, F-4** (and far-fetched F-60): new
`tests/10-same-email-different-details.sql`:

```sql
-- name: Same email, different name; seconds apart
-- checks: Records with the same email are one person even when the names differ; created_at is compared to the second, so of two equal records created in the same minute the earlier one is kept, not the lower id; an email with a space in the middle is a different email.
INSERT INTO applicants VALUES
    (3001, 'Kim Lee',       'kim.lee@mail.example',       '07700 900311', NULL,                              NULL, '2025-04-02 09:00:00'),
    (3002, 'Kimberly Lee',  'Kim.Lee@mail.example',       '07700 900311', 'https://files.example/cv/kl2.pdf', NULL, '2025-05-10 14:30:00'),
    (3003, 'Orrin Vasquez', 'orrin.v@inbox.example',      NULL,           NULL,                              NULL, '2025-03-18 10:15:40'),
    (3004, 'orrin vasquez', 'orrin.v@inbox.example',      NULL,           NULL,                              NULL, '2025-03-18 10:15:05'),
    (3005, 'Lee Park',      'lee park@mail.example',      NULL,           NULL,                              NULL, '2025-06-06 09:00:00'),
    (3006, 'Lee Park',      'leepark@mail.example',       NULL,           NULL,                              NULL, '2025-06-07 09:00:00');
```

Reference: `3001 → 3002`, `3003 → 3004`. `match-name-too` loses `3001 → 3002`; the two
space-stripping candidates add `3006 → 3005`; `tie-by-minute` gives `3004 → 3003`.
Domain note: rows 3005/3006 rest on an email with a space in the middle being legal data
(`_domains/hr.md` only mentions "stray leading/trailing spaces"). If it isn't, drop those two
rows and F-3/F-4 become untestable; F-2 doesn't depend on them.

### F-5, F-6. 0074 `may-days-any-year`, `iso-week-any-year` — real, Medium and Low

Same query as the reference with the week filter changed to:

```sql
-- may-days-any-year (Medium)
WHERE EXTRACT(MONTH FROM m.sent_at) = 5 AND EXTRACT(DAY FROM m.sent_at) BETWEEN 5 AND 11
-- iso-week-any-year (Low)
WHERE EXTRACT(WEEK FROM m.sent_at) = 19
```

(each followed by the reference's two ban conditions). Wrong: "the week of Monday 5 May to
Sunday 11 May **2025**". The same slip as chunk 18's "month of any year" group; every test's
messages are in May 2025 (the generated one runs 3 to 13 May 2025), so the year is never tested.

**Fix (both)**: new `tests/10-the-same-week-a-year-earlier.sql`:

```sql
-- name: The same week a year earlier
-- checks: Messages from 6 to 10 May 2024 (the same dates, and the same ISO week number, a year earlier) are outside the week and give no rows.
INSERT INTO users VALUES
    (4701, 'orchard_oona', NULL),
    (4702, 'kiln_kasper',  NULL),
    (4703, 'reed_rafaela', NULL);
INSERT INTO direct_messages VALUES
    (1107001, 4701, 4702, '2024-05-06 10:00:00', NULL),
    (1107002, 4702, 4701, '2024-05-06 10:20:00', 1107001),
    (1107003, 4703, 4701, '2024-05-08 18:45:00', NULL),
    (1107004, 4701, 4703, '2024-05-10 08:05:00', 1107003),
    (1107005, 4701, 4702, '2025-05-06 09:30:00', NULL),
    (1107006, 4702, 4701, '2025-05-06 09:50:00', 1107005),
    (1107007, 4703, 4702, '2025-05-08 21:15:00', NULL);
```

Reference: `2025-05-06, 2, 50.0` and `2025-05-08, 1, 0.0`. Both candidates add three rows for
6, 8 and 10 May 2024.

### F-7. 0073 `first-by-day-then-id` — real, Low

```sql
WITH delivered AS (
    SELECT order_id, customer_id, ordered_at, amount,
           FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at::date, order_id) AS first_amount,
           FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at::date DESC, order_id DESC) AS latest_amount
    FROM orders
    WHERE status = 'delivered'
)
SELECT order_id, customer_id, ordered_at, amount, first_amount, latest_amount, amount - first_amount AS change_from_first
FROM delivered
WHERE ordered_at >= '2025-01-01' AND ordered_at < '2025-07-01';
```

Wrong: "Orders go in time order by `ordered_at`; two … at **exactly the same moment** go by
`order_id`". Sorting by the day and then the id passes all seven tests, the generated one too:
no customer's first or latest day has two delivered orders whose ids run against their times.

**Fix**: new `tests/08-same-day-different-times.sql`:

```sql
-- name: Two orders on the same day
-- checks: Orders on the same day at different times go by the time, not by order_id: the morning order is the first even though its id is higher, and the evening order is the latest even though its id is lower.
INSERT INTO orders VALUES
    (1601, 61, 'delivered', 80.00, '2025-03-10 18:30:00'),
    (1602, 61, 'delivered', 35.00, '2025-03-10 08:15:00'),
    (1603, 61, 'delivered', 52.00, '2025-05-20 21:45:00'),
    (1604, 61, 'delivered', 99.00, '2025-05-20 07:00:00'),
    (1605, 62, 'delivered', 18.50, '2025-04-02 12:00:00');
```

Reference: customer 61's rows all have first 35.00 and latest 52.00. The candidate gives 80.00
and 99.00.

### F-8. 0080 `sum-distinct-bands` — real, Low

```sql
WITH bands AS (
    SELECT l.line_id, l.quantity, l.unit_price, LEAST(l.quantity, t.to_unit) - t.from_unit + 1 AS band_units, t.discount_pct
    FROM trade_lines l LEFT JOIN volume_tiers t ON t.from_unit <= l.quantity
),
per_line AS (
    SELECT line_id, quantity, quantity * unit_price AS list_total,
           ROUND(COALESCE(SUM(DISTINCT band_units * unit_price * discount_pct / 100), 0), 2) AS discount
    FROM bands GROUP BY line_id, quantity, unit_price
)
SELECT line_id, quantity, list_total, discount, list_total - discount AS net_total FROM per_line;
```

Wrong: "the line's total discount, **added up over all its tiers**". Two bands of a line that come
to the same amount are added once. No test has such a line (600 generated lines included). The
habitual-`DISTINCT` slip that A-1 found in 0001.

**Fix**: new `tests/10-two-bands-worth-the-same.sql`:

```sql
-- name: Two bands worth the same
-- checks: On a 39-unit line the 20 units at 5% and the 10 units at 10% come to the same amount; both are added, not counted once.
INSERT INTO volume_tiers VALUES
    (1, 10,   29,  5),
    (2, 30, NULL, 10);
INSERT INTO trade_lines VALUES
    (5901, 1901, 104,  9, 12.00),
    (5902, 1901, 110, 29,  6.50),
    (5903, 1902, 116, 39,  4.00),
    (5904, 1902, 122, 39, 17.35),
    (5905, 1903, 130, 45,  8.20);
```

Reference: discounts 0.00, 6.50, 8.00, 34.70, 21.32. The candidate gives 4.00 for line 5903 and
17.35 for 5904.

### F-9. 0082 `distinct-start-times` — real, Low

Same query as the reference with both counts changed to:

```sql
COUNT(DISTINCT s.started_at) FILTER (WHERE …) AS last_year_subs,
COUNT(DISTINCT s.started_at) FILTER (WHERE …) AS this_year_subs
```

Wrong: "Each row of `subscriptions` is one new subscription, and **every row counts**". Two
viewers starting the same plan in the same second are counted once. No test, not even the
3,000-row generated one, has two rows of one plan with the same `started_at` inside a window.
(`distinct-viewers` is caught, but only by the generated test, as chunk 18 noted.)

**Fix** (also catches far-fetched F-62 and gives `distinct-viewers` a hand-written test): new
`tests/12-sign-ups-at-the-same-moment.sql`:

```sql
-- name: Sign-ups at the same moment
-- checks: Every row is a subscription: two viewers starting the same plan in the same second are two, and a viewer who starts the same plan twice in one day has two.
INSERT INTO plans VALUES
    ('basic',    1),
    ('standard', 2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (1201, 31, 'basic',    '2024-01-10 12:00:00'),
    (1202, 32, 'basic',    '2024-01-10 12:00:00'),
    (1203, 33, 'standard', '2024-02-05 09:30:00'),
    (1204, 34, 'basic',    '2025-01-20 18:00:00'),
    (1205, 35, 'standard', '2025-02-01 08:00:00'),
    (1206, 36, 'standard', '2025-02-01 08:00:00'),
    (1207, 37, 'premium',  '2025-03-01 10:00:00'),
    (1208, 37, 'premium',  '2025-03-01 21:00:00');
```

Reference: `basic, 2, 1, -50.0`; `standard, 1, 2, 100.0`; `premium, 0, 2, NULL`.
`distinct-start-times` gives `basic, 1, 1, 0.0` and `standard, 1, 1, 0.0`.
Domain note: rows 1207/1208 (one viewer, same plan twice in a day) are only there for F-62;
drop 1208 if a same-day comeback on the same plan isn't wanted in the data.

### F-10. 0084 `cutoff-includes-joins` — real, Low

Same query as the reference with the cut-off changed to:

```sql
cut_off AS (
    SELECT GREATEST((SELECT MAX(started_at) FROM sessions), (SELECT MAX(joined_at) FROM players))::date AS last_day
)
```

Wrong: "The **cut-off date** is the date of the latest `started_at` in `sessions`". Taking the
latest event of either table reads as "the latest day in the data". In every test the latest
session is on or after the latest join's day (or the difference doesn't cross a month end).

**Fix**: new `tests/11-joined-after-the-last-session.sql`:

```sql
-- name: A player who joined after the last session
-- checks: The cut-off comes from sessions only: a player joining on 31 August, after the latest session started on 30 August, doesn't make August observable.
INSERT INTO players VALUES
    (3901, 'bracken',  '2025-07-04 10:00:00'),
    (3902, 'larkspur', '2025-08-31 09:00:00');

INSERT INTO sessions VALUES
    (59001, 3901, '2025-07-04 10:05:00', '2025-07-04 10:40:00'),
    (59002, 3901, '2025-08-30 20:00:00', '2025-08-30 20:30:00');
```

Reference: `2025-07-01, 1, 100.0, NULL, NULL, NULL` and `2025-08-01, 1, NULL, NULL, NULL, NULL`.
The candidate gives `2025-07-01, 1, 100.0, 100.0, NULL, NULL` and `2025-08-01, 1, 0.0, NULL, …`.

### F-11. 0081 `needs-account` — real, Low (chunk 18 B-14 seed; rests on the domain)

```sql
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

Wrong: "A **card purchase** is a `debit` with a `merchant_category`", nothing about the account.
Still passes: every NULL-account row in the tests is an uncategorised credit.

**Fix**: a new file instead of chunk 18's extra row in test 05 (so no expected output changes),
`tests/09-purchases-on-an-unmatched-account.sql`:

```sql
-- name: Card purchases with no account
-- checks: A debit with a merchant category is a card purchase whatever its account_id: purchases on rows with no account still count, in 2025 and in 2024.
INSERT INTO transactions VALUES
    (70901, 5061, 'debit',   80.00, '2024-10-08 13:00:00', 'dining',        'Saffron Yard'),
    (70902, NULL, 'debit',   20.00, '2024-10-19 17:40:00', 'groceries',     'Fernhill Market, account unmatched'),
    (70903, 5061, 'debit',   40.00, '2025-10-21 19:00:00', 'online_retail', 'Parcelbird'),
    (70904, NULL, 'debit',   25.00, '2025-10-05 12:00:00', 'dining',        'Saffron Yard, account unmatched'),
    (70905, NULL, 'credit', 500.00, '2025-10-02 11:00:00', NULL,            'Unmatched reference QB-90552');
```

Reference: `2025-10-01, 65.00, 100.00, -35.0`. The candidate gives `2025-10-01, 40.00, 80.00, -50.0`.
Domain note: `_domains/finance.md` describes a NULL `account_id` as "a payment the bank
**received** but hasn't matched" (a credit), and a merchant category as set on card payments. A
card purchase with no account may therefore not be legal data. If it isn't, this is untestable:
skip, as chunk 18's group 5 did.

## Correct answers (no test needed): 18

None is worth an `alt/` except possibly F-12. The full SQL is in `_hunt/`.

| Id | Problem | Candidate | What it does | Note |
|---|---|---|---|---|
| F-12 | 0072 | `no-zero-grand-total` | `UNION ALL` answer whose grand-total part has `HAVING COUNT(*) > 0` | chunk 18 B-27 seed, see below |
| F-13 | 0071 | `nulls-left-in` | no `IS NOT NULL` filter; NULLs sort last in the `LEAD` window and drop out at `next - n > 1` | always right in Postgres |
| F-14 | 0074 | `float-round` | `ROUND((replied::float8 / COUNT(*) * 100)::numeric, 1)` | same reasoning as A-15 |
| F-15 | 0075 | `match-no-pos-half-plus-one` | `pos / 2 + 1` for `(pos + 1) / 2` | equal for odd `pos` |
| F-16 | 0077 | `end-inclusive` | `used_at <= '2025-07-01'` | that one instant is in July, outside the six months compared |
| F-17 | 0077 | `june-as-total-users` | `june_users` = `MAX(users)` | June is the largest month of a feature that grew every month |
| F-18 | 0078 | `covering-buckets-half-n` | averages non-empty buckets with `psf >= n/2.0 AND psf - plays <= n/2.0` | another form of `alt/average-covering-buckets` |
| F-19 | 0078 | `rounded-one-place` | `ROUND(median, 1)` | a median ends in .0 or .5 |
| F-20 | 0079 | `filled-counts-email` | counts the email as a fourth filled field | the same +1 for every record in a group |
| F-21 | 0080 | `clamp-all-tiers` | joins every tier, `GREATEST(…, 0)` on the band | `alt/lateral-greatest-least` as a join |
| F-22 | 0080 | `four-place-bands` | rounds each band to 4 places, then the sum to 2 | a band is exact at 4 places (cent price × whole percent) |
| F-23 | 0080 | `float-discount` | band amounts in `float8`, `::numeric` then `ROUND(…, 2)` | the cast keeps 15 digits, so test 08's half cent still rounds up |
| F-24 | 0081 | `growth-from-rounded-ratio` | `ROUND(cur / prev - 1, 3) * 100` | same value as rounding the percentage to 1 place |
| F-25 | 0082 | `mmdd-text-compare` | `to_char(started_at, 'MM-DD') <= to_char(cut_day, 'MM-DD')` in both years | `alt/month-and-day-pairs` as text |
| F-26 | 0082 | `this-year-whole-year` | this year's window is the cut-off's whole calendar year | nothing is later than the cut-off |
| F-27 | 0083 | `months-2025-by-year-part` | `EXTRACT(YEAR FROM ordered_at) = 2025` | |
| F-28 | 0083 | `first-order-flag-distinct` | new: an order equals the first-ever order time; returning: an order in a later month than the first | counts distinct customers per class |
| F-29 | 0083 | `returning-as-buyers-minus-new` | returning = the month's distinct buyers minus its new buyers | |

F-12 (0072, seed): still passes, and is right only because the statement is ambiguous when nobody
is current ("one grand total" against "No row has a headcount of 0"; the reference returns a
grand total of 0 there, this answer returns nothing). Chunk 18's wording still settles it: after
"covering everyone who still works here" add "At least one person always still works here." No
empty test. With that sentence it is a plain correct answer; not needed as an alt
(`alt/union-all.sql` is the same shape).

## Settled classes (listed briefly)

**`<= '… 23:59:59'` end of period (5), skip as chunk 18 decided:**
F-30 0073 `end-235959`, F-31 0074 `end-235959`, F-32 0077 `end-235959`, F-33 0081 `end-235959`,
F-34 0083 `end-235959`. All test times are whole seconds.

**Missing or short final `ORDER BY` that Postgres happens to satisfy (7), untestable:**
the rows reach the end already sorted by the window or grouping sort, and they pass with the test
rows reversed too.

| Id | Problem | Candidate | Final `ORDER BY` |
|---|---|---|---|
| F-35 | 0071 | `no-order-by` | none |
| F-36 | 0071 | `order-by-account-only` | `account_id` |
| F-37 | 0075 | `no-order-by` | none |
| F-38 | 0075 | `order-by-cup-only` | `tournament_id` |
| F-39 | 0076 | `order-campaign-only` | `campaign_id` |
| F-40 | 0083 | `no-order-by` | none |
| F-41 | 0084 | `no-order-by` | none |

Suggested *Common mistakes* line, one per problem (0071, 0075, 0076, 0083, 0084), in the style of
A-21: "Leaving out the final `ORDER BY` (or its second column) happens to pass, because the rows
come out of the window/grouping step already sorted; only the last `ORDER BY` fixes the output
order, so write it in full."

## Untestable (18 more)

Wrong in principle, but the row that would show it is ruled out by the domain conventions
(`problems/_domains/`) or by the statement's own data notes. Recommended: skip all (F-42 and F-43
have an optional row if the convention is relaxed).

| Id | Problem | Candidate | Change from the reference | Why no test |
|---|---|---|---|---|
| F-42 | 0083 | `end-inclusive` | `ordered_at <= '2026-01-01'` | needs an order at 00:00:00 on 1 Jan 2026; e-commerce timestamps are "between 2023 and 2025" |
| F-43 | 0083 | `no-upper-bound` | `ordered_at >= '2025-01-01'` only | same |
| F-44 | 0072 | `future-leaving-date` | `left_on IS NULL OR left_on > CURRENT_DATE` | HR dates are 2015 to 2025 (same case as A-4; also clock-dependent) |
| F-45 | 0072 | `left-on-not-past` | `left_on IS NULL OR left_on > DATE '2025-12-31'` | same |
| F-46 | 0072 | `unassigned-sentinel-999` | block order by `COALESCE(department_id, 999)` | department ids are tens (10, 20, …) |
| F-47 | 0071 | `positive-numbers-only` | `WHERE cheque_number > 0` | serials are six digits |
| F-48 | 0071 | `first-missing-as-text-order` | `ORDER BY account_id, (cheque_number + 1)::text` | six-digit serials sort the same as text |
| F-49 | 0073 | `case-insensitive-status` | `status ILIKE 'deliver%'` | five lower-case statuses |
| F-50 | 0074 | `reply-from-recipient` | reply must have `rep.sender_id = m.recipient_id` | "Only the recipient of a message can reply to it" (`social.md`) |
| F-51 | 0074 | `reply-after-message` | reply must have `rep.sent_at > m.sent_at` | a reply can't precede its message |
| F-52 | 0075 | `not-yet-withdrawn` | `withdrawn_at IS NULL OR withdrawn_at > CURRENT_TIMESTAMP` | a withdrawal time is never in the future |
| F-53 | 0079 | `needs-at-sign` | email without `@` treated as missing | emails are on `.example` domains |
| F-54 | 0080 | `open-tier-sentinel-999` | `COALESCE(to_unit, 999)` | quantities run "up to a few hundred" |
| F-55 | 0081 | `case-insensitive-debit` | `LOWER(direction) = 'debit'` | lower-case `credit`/`debit` only |
| F-56 | 0081 | `not-credit` | `direction <> 'credit'` | two directions only |
| F-57 | 0081 | `empty-category-as-none` | `NULLIF(TRIM(merchant_category), '') IS NOT NULL` | categories are seven values or NULL |
| F-58 | 0081 | `from-2025-on` | `cur.month >= '2025-01-01'`, no upper bound | "The data covers 2023 to 2025" |
| F-59 | 0081 | `latest-year` | reports the latest year in the data | same |

F-42/F-43: the statement spells the upper bound out ("up to, but not including, 00:00 on
1 January 2026") and no test touches it. If one order at that instant is allowed, new
`tests/07-first-moment-of-2026.sql` catches both (checked in the scratch copy):

```sql
-- name: The first moment of 2026
-- checks: An order at exactly 00:00:00 on 1 January 2026 is outside the report: no January 2026 row.
INSERT INTO orders VALUES
    (4101, 41, 50.00, '2024-11-12 10:00:00'),
    (4102, 41, 22.00, '2025-12-30 16:00:00'),
    (4103, 42, 64.00, '2025-12-31 23:59:59'),
    (4104, 42, 18.25, '2026-01-01 00:00:00'),
    (4105, 43, 31.00, '2026-01-01 00:00:00');
```

Reference: `2025-12-01, 1, 1`. Both candidates add `2026-01-01, 1, 1`. (0073's test 04 does the
same thing for its 1 July bound, which is inside the convention's range.)

F-44/F-45 are the same question as A-4/A-5 in 0004; decide them together. A-4's test idea
(`left_on` of `2099-12-31`) would catch both here too.

## Far-fetched (6): skip

| Id | Problem | Candidate | Change from the reference | Would need |
|---|---|---|---|---|
| F-60 | 0079 | `tie-by-minute` | `ORDER BY filled DESC, date_trunc('minute', created_at), applicant_id` | two equal records seconds apart with ids against time (rows 3003/3004 of the F-2 test catch it anyway) |
| F-61 | 0079 | `filled-distinct-links` | counts `cv_url` and `portfolio_url` once when they are the same link | a record with one link in both fields |
| F-62 | 0082 | `distinct-viewer-days` | `COUNT(DISTINCT (s.viewer_id, s.started_at::date))` | one viewer starting one plan twice in a day (rows 1207/1208 of the F-9 test catch it anyway) |
| F-63 | 0079 | `strips-plus-tag` | removes `+tag` before the `@` | `a+x@…` and `a@…` as two people |
| F-64 | 0071 | `account-as-text-order` | `ORDER BY account_id::text, first_missing` | account ids of four and five digits in one test (ids start at 5001) |
| F-65 | 0075 | `order-cup-as-text` | `ORDER BY tournament_id::text, match_no` | cup ids of three and four digits in one test (ids start at 101) |

## Clean

No problem had every candidate caught, but these have nothing judged real:

- 0071: 15 candidates; the 6 that pass are 1 correct, 2 missing `ORDER BY`, 2 untestable, 1 far-fetched.
- 0072: 16 candidates; the 4 that pass are the seed (correct once the wording is added) and 3 untestable. `count-distinct-names` is caught only by the generated test.
- 0075: 14 candidates; the 5 that pass are 1 correct, 2 missing `ORDER BY`, 1 untestable, 1 far-fetched.
- 0076: 15 candidates; only the short `ORDER BY` passes.
- 0078: 13 candidates; the 2 that pass are correct.
- 0083: 15 candidates; nothing real unless a 1 January 2026 order is allowed (F-42, F-43).

## Group 5 seeds

- 0072 grand total when nobody is current (B-27): `no-zero-grand-total` still passes (F-12).
  Correct once the statement says someone always still works here; wording only, no test.
- 0079 removing every space in the email (B-17): `email-inner-spaces` still passes (F-3), and so
  does the regex form (F-4). Real, Low; two rows in the F-2 test catch both, if an email with an
  inner space is legal data.
- 0081 requiring `account_id` (B-14): `needs-account` still passes (F-11). Real, Low; a new test
  file catches it without changing test 05, if a card purchase with no account is legal data.
- 0081 the 0.00 purchase (B-25) is closed: the statement now says "Every amount is more than 0."
- 0082 (`plan` tie-break, B-10) and 0084 (cut-off from `ended_at`, B-9) are fixed and live:
  `order-screen-only` fails test 11, and the cut-off candidates other than F-10 are all caught.

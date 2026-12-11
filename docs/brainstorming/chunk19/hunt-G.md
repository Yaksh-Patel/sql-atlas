Model: `claude-fable-5-2`

# Chunk 19, hunt G: problems 0085 to 0096

Run: `npm run -s hunt:traps -- --only 0085,0086,0087,0088,0089,0090,0091,0092,0093,0094,0095,0096`
→ `187 candidates in 12 problems: 138 caught, 49 holes (0 order-only), 0 errors`.
Candidates are in `_hunt/<NNNN-slug>/`.

Of the 49 that pass: **10 real** (3 Medium, 7 Low), 16 correct, 19 untestable, 4 far-fetched. No High.

Every proposed test below was checked in a scratch copy of the problems (outside the repo) with
`--candidates … --problems …`: the reference and every `alt/` pass it, and it catches the
candidates named. All are **new** test files with plain `INSERT … VALUES` rows; no existing
expected output changes. Four of the fixes (G-3, G-8, G-9, G-10) rest on what counts as legal
data in `problems/_domains/`; each says so.

## Summary

| Problem | Candidates | Caught | Holes | Errors |
|---|---|---|---|---|
| 0085 onboarding-checklist-drop-off | 15 | 10 | 5 | 0 |
| 0086 referral-to-first-session-on-time | 20 | 18 | 2 | 0 |
| 0087 mandatory-training-still-to-do | 16 | 12 | 4 | 0 |
| 0088 survey-answer-rates | 15 | 6 | 9 | 0 |
| 0089 bin-location-codes | 15 | 12 | 3 | 0 |
| 0090 page-load-median-and-p90 | 14 | 10 | 4 | 0 |
| 0091 contacts-across-email-and-post | 16 | 12 | 4 | 0 |
| 0092 conversations-from-direct-messages | 14 | 10 | 4 | 0 |
| 0093 leave-days-overlaps-counted-once | 20 | 19 | 1 | 0 |
| 0094 click-through-rate-per-campaign | 12 | 8 | 4 | 0 |
| 0095 conversion-by-experiment-variant | 15 | 12 | 3 | 0 |
| 0096 members-who-went-quiet-in-november | 15 | 9 | 6 | 0 |
| **Total** | **187** | **138** | **49** | **0** |

## Real holes

### G-1, G-2. 0091 `quarter-any-year`, `months-any-year` — real, Medium

```sql
-- quarter-any-year
WITH contacts AS (
    SELECT customer_id, sent_at::date AS contact_on, sent_at AS at, 'email' AS channel, template AS kind
    FROM customer_emails
    WHERE NOT bounced AND EXTRACT(QUARTER FROM sent_at) = 3
    UNION ALL
    SELECT recipient_id, posted_on, posted_on::timestamp, 'post', letter_type
    FROM letters
    WHERE EXTRACT(QUARTER FROM posted_on) = 3
)
SELECT customer_id,
       COUNT(*) AS contacts,
       MAX(contact_on) AS last_contact_on
FROM contacts
GROUP BY customer_id;
```

```sql
-- months-any-year
WITH contacts AS (
    SELECT customer_id, sent_at::date AS contact_on, sent_at AS at, 'email' AS channel, template AS kind
    FROM customer_emails
    WHERE NOT bounced AND EXTRACT(MONTH FROM sent_at) IN (7, 8, 9)
    UNION ALL
    SELECT recipient_id, posted_on, posted_on::timestamp, 'post', letter_type
    FROM letters
    WHERE EXTRACT(MONTH FROM posted_on) BETWEEN 7 AND 9
)
SELECT customer_id,
       COUNT(*) AS contacts,
       MAX(contact_on) AS last_contact_on
FROM contacts
GROUP BY customer_id;
```

Wrong: "The quarter runs from 00:00 on 1 July 2025 up to, but not including, 00:00 on 1 October
2025." Every row in every test (the generated one runs May to November 2025) is in 2025, so the
year is never tested. This is the "month of any year" class chunk 18 fixed in ten problems
(group 1); 0091 was not on that list. `EXTRACT(QUARTER …) = 3` is a natural first answer here.

**Fix**: new `tests/07-other-years.sql` (the finance conventions allow 2023 to 2025):

```sql
-- name: The same quarter in other years
-- checks: Contacts from July to September of 2023 and 2024 are outside the quarter: they add nothing to the count and a customer contacted only then has no row.
INSERT INTO customer_emails VALUES
    (415001, 51, '2024-07-15 10:00:00', 'statement_ready',  false),
    (415002, 51, '2025-07-15 10:00:00', 'statement_ready',  false),
    (415003, 52, '2024-09-30 21:40:00', 'payment_reminder', false),
    (415004, 53, '2023-08-19 08:05:00', 'card_expiry',      false),
    (415005, 53, '2025-08-19 08:05:00', 'card_expiry',      false);

INSERT INTO letters VALUES
    (655001, 51, '2024-08-04', 'statement'),
    (655002, 52, '2023-09-02', 'statement'),
    (655003, 53, '2025-07-21', 'rate_change'),
    (655004, 54, '2024-09-30', 'annual_summary'),
    (655005, 54, '2025-09-01', 'statement');
```

Reference: `51, 1, 2025-07-15`; `53, 2, 2025-08-19`; `54, 1, 2025-09-01`. Both candidates give
`51, 3`, `52, 2, 2024-09-30`, `53, 3` and `54, 2`. Worth keeping one of the two as a trap
(`quarter-without-year.sql`).

### G-3. 0092 `ordered-by-message-id` — real, Medium (rests on the domain)

```sql
-- ordered-by-message-id
WITH paired AS (
    SELECT message_id,
           LEAST(sender_id, recipient_id)    AS user_a,
           GREATEST(sender_id, recipient_id) AS user_b,
           sent_at,
           LAG(sent_at) OVER (PARTITION BY LEAST(sender_id, recipient_id), GREATEST(sender_id, recipient_id)
                              ORDER BY message_id) AS prev_sent_at
    FROM direct_messages
),
numbered AS (
    SELECT user_a, user_b, sent_at,
           SUM(CASE WHEN prev_sent_at IS NULL OR sent_at - prev_sent_at >= INTERVAL '60 minutes' THEN 1 ELSE 0 END)
               OVER (PARTITION BY user_a, user_b ORDER BY message_id) AS conversation_no
    FROM paired
)
SELECT user_a,
       user_b,
       MIN(sent_at) AS started_at,
       MAX(sent_at) AS ended_at,
       COUNT(*)     AS messages
FROM numbered
GROUP BY user_a, user_b, conversation_no
ORDER BY user_a, user_b, started_at;
```

Wrong: "Take each pair's messages, in both directions, **in time order**." In every test,
including the generated one and test 07 (rows stored newest first), `message_id` rises with
`sent_at`, so ordering by the id passes. Ordering by the key is a common shortcut; the site
already treats it as a mistake elsewhere (0083 lowest `order_id`, 0086 shuffled appointment ids).

**Domain note**: `_domains/social.md` says only "Message ids from 1100001"; it doesn't say ids
follow `sent_at`. If ids are meant to be chronological, this is untestable: skip. Otherwise add a
line there ("message ids are not in time order: a message written offline is stored when the
phone reconnects") and the test.

**Fix**: new `tests/09-ids-out-of-time-order.sql`:

```sql
-- name: Message ids out of time order
-- checks: Message ids don't follow sent_at here (messages queued offline were stored late); a pair's messages are still taken in time order, not id order.
INSERT INTO direct_messages VALUES
    (1108003, 4701, 4702, '2025-05-10 09:00:00'),
    (1108001, 4702, 4701, '2025-05-10 09:30:00'),
    (1108002, 4701, 4702, '2025-05-10 11:00:00'),
    (1108004, 4702, 4701, '2025-05-10 11:20:00'),
    (1108006, 4703, 4701, '2025-05-10 14:00:00'),
    (1108005, 4701, 4703, '2025-05-10 14:10:00');
```

Reference: `4701, 4702, 09:00:00, 09:30:00, 2`; `4701, 4702, 11:00:00, 11:20:00, 2`; `4701,
4703, 14:00:00, 14:10:00, 2`. The candidate walks 4701/4702 as 09:30, 11:00, 09:00, 11:20 and
returns three conversations for that pair (1, 2 and 1 messages).

### G-4, G-5, G-6. 0088 `words-as-skip`, `needs-alphanumeric`, `text-null-string` — real, Low (chunk 18 seed)

```sql
-- words-as-skip
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE lower(btrim(a.value)) NOT IN ('', 'null', 'n/a', 'none', '-')) AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE lower(btrim(a.value)) NOT IN ('', 'null', 'n/a', 'none', '-')) / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;
```

```sql
-- needs-alphanumeric
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE a.value ~ '[A-Za-z0-9]') AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE a.value ~ '[A-Za-z0-9]') / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;
```

```sql
-- text-null-string
SELECT a.key AS question, COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE btrim(a.value::text, '" ') NOT IN ('', 'null')) AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE btrim(a.value::text, '" ') NOT IN ('', 'null')) / COUNT(*), 1) AS answer_rate
FROM survey_responses r CROSS JOIN LATERAL jsonb_each(r.answers) AS a (key, value)
GROUP BY a.key;
```

Wrong: "A question that was shown but **skipped** has the JSON `null` value, or a string that is
empty or only spaces." A comment of `"none"`, `"n/a"`, `"-"`, `"?"` or the string `"null"` is an
answer. No test has such text (`comments` is free text, so it is legal). The third is the likeliest
in practice: `jsonb_each` plus `value::text <> 'null'` can't tell JSON null from the string
`"null"`.

**Fix (all three)**: new `tests/08-short-and-odd-answers.sql`:

```sql
-- name: Short and odd answers
-- checks: Text such as "none", "n/a", "-", "null" and "?" is an answer: only JSON null and empty or all-space strings are skips.
INSERT INTO survey_responses VALUES
    (71, 5600, 3, '2025-11-12 09:00:00', '{"delivery_rating": 5, "packaging_rating": 4, "heard_from": "friend", "would_recommend": true, "comments": "none"}'),
    (72, 5601, 3, '2025-11-12 10:00:00', '{"delivery_rating": 4, "packaging_rating": 4, "heard_from": "search", "would_recommend": true, "comments": "n/a"}'),
    (73, 5602, 3, '2025-11-13 11:00:00', '{"delivery_rating": 3, "packaging_rating": 5, "heard_from": "podcast", "would_recommend": false, "comments": "-"}'),
    (74, 5603, 3, '2025-11-13 12:00:00', '{"delivery_rating": 5, "packaging_rating": 5, "heard_from": "friend", "would_recommend": true, "comments": "null"}'),
    (75, 5604, 3, '2025-11-14 13:00:00', '{"delivery_rating": 2, "packaging_rating": 3, "heard_from": "newsletter", "would_recommend": false, "comments": "?"}'),
    (76, 5605, 3, '2025-11-14 14:00:00', '{"delivery_rating": 4, "packaging_rating": 4, "heard_from": "instagram", "would_recommend": true, "comments": ""}');
```

Reference for `comments`: shown 6, answered 5, 83.3 (the other four questions are 6, 6, 100.0).
`words-as-skip` gives answered 1 (16.7), `needs-alphanumeric` 3 (50.0), `text-null-string` 4
(66.7).

### G-7. 0087 `contractor-name-match` — real, Low

```sql
-- contractor-name-match
SELECT e.employee_id, e.full_name, c.course_code
FROM employees AS e
CROSS JOIN courses AS c
WHERE c.mandatory
  AND e.left_on IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM training_completions AS t
      WHERE (t.employee_id = e.employee_id OR t.contractor_name = e.full_name)
        AND t.course_code = c.course_code
  );
```

Wrong: "Rows for contractors have a blank (NULL) `employee_id` and settle nothing for anyone."
Matching a contractor row to an employee by name (a contractor who "must be" the same person) is
an over-eager join. The four contractor names in the tests never match an employee's name. The HR
conventions say two people can share a name and contractors are not in `employees`, so the data
is legal.

**Fix**: new `tests/09-contractor-with-a-staff-name.sql`:

```sql
-- name: A contractor with an employee's name
-- checks: A contractor's completion settles nothing even when the contractor has the same name as a current employee.
INSERT INTO employees VALUES
    (81, 'Ruth Delaney', '2021-04-12', NULL),
    (82, 'Kwame Asante', '2023-09-04', NULL),
    (83, 'Clara Novak',  '2019-02-18', '2024-06-28');

INSERT INTO courses VALUES
    ('HS-101', 'Health and safety at work', true),
    ('DP-101', 'Data protection basics',    true),
    ('FA-201', 'First aid at work',         false);

INSERT INTO training_completions VALUES
    (601, NULL, 'Ruth Delaney', 'HS-101', '2025-02-03'),
    (602, NULL, 'Ruth Delaney', 'DP-101', '2025-02-04'),
    (603, 81,   NULL,           'HS-101', '2021-04-19'),
    (604, NULL, 'Kwame Asante', 'HS-101', '2025-04-14'),
    (605, 82,   NULL,           'DP-101', '2023-09-11');
```

Reference: `81, Ruth Delaney, DP-101` and `82, Kwame Asante, HS-101`. The candidate returns no
rows.

### G-8. 0086 `any-non-assessment-is-session` — real, Low (rests on the domain)

```sql
-- any-non-assessment-is-session
WITH assessed AS (
    SELECT r.referral_id, MIN(a.scheduled_at) AS assessed_at
    FROM referrals r
    JOIN appointments a ON a.referral_id = r.referral_id
    WHERE a.visit_type = 'physio_assessment'
      AND a.status = 'completed'
      AND a.scheduled_at::date BETWEEN r.referred_on AND r.referred_on + 14
    GROUP BY r.referral_id
),
started AS (
    SELECT DISTINCT a.referral_id
    FROM assessed a
    JOIN appointments s ON s.referral_id = a.referral_id
    WHERE s.visit_type <> 'physio_assessment'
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

Wrong: "only the visit types `physio_assessment` and `physio_session`" count. No test has an
appointment of another type **with** a `referral_id` (the `gp_checkup` rows all have NULL), so
the session-side type filter is never exercised; the assessment-side one is only exercised by
sessions.

**Domain note**: `_domains/healthcare.md` says "Referral appointments use the visit types
`physio_assessment` … and `physio_session`", which reads as "no other type ever carries a
referral". If so, this is untestable: skip. The statement's own rule suggests other types can
turn up, and the same file says appointments are "recorded against a referral by hand".

**Fix**: new `tests/10-other-visits-on-a-referral.sql`:

```sql
-- name: Other visit types recorded against a referral
-- checks: A GP check-up booked under a referral is neither its assessment nor a session: only physio_assessment and physio_session count.
INSERT INTO referrals VALUES
    (48001, 1801, '2025-11-03'),
    (48002, 1802, '2025-11-04'),
    (48003, 1803, '2025-11-10');

INSERT INTO appointments VALUES
    (5801, 1801, 48001, 'physio_assessment', 'completed', '2025-11-05 09:00:00'),
    (5802, 1801, 48001, 'gp_checkup',        'completed', '2025-11-12 09:00:00'),
    (5803, 1802, 48002, 'physio_assessment', 'completed', '2025-11-06 10:00:00'),
    (5804, 1802, 48002, 'physio_session',    'completed', '2025-11-13 10:00:00'),
    (5805, 1803, 48003, 'gp_checkup',        'completed', '2025-11-12 11:00:00'),
    (5806, 1803, 48003, 'physio_session',    'completed', '2025-11-19 11:00:00');
```

Reference: `2025-11-01, 3, 2, 1, 33.3`. The candidate gives `3, 2, 2, 66.7` (48001's check-up
counts as its session). Referral 48003 also catches a query with no type filter on the
assessment.

### G-9. 0095 `first-exposure-by-id` — real, Low (rests on the domain)

```sql
-- first-exposure-by-id
WITH assigned AS (
    SELECT user_id,
           MIN(variant)    AS variant,
           (ARRAY_AGG(exposed_at ORDER BY exposure_id))[1] AS first_exposed_at
    FROM experiment_exposures
    WHERE experiment = 'upgrade_page_annual'
    GROUP BY user_id
    HAVING COUNT(DISTINCT variant) = 1
),
flagged AS (
    SELECT a.variant,
           EXISTS (SELECT 1
                   FROM events e
                   WHERE e.user_id = a.user_id
                     AND e.event_type = 'upgrade_purchase'
                     AND e.occurred_at >= a.first_exposed_at) AS bought
    FROM assigned a
)
SELECT variant,
       COUNT(*) AS users,
       COUNT(*) FILTER (WHERE bought) AS converted,
       ROUND(100.0 * COUNT(*) FILTER (WHERE bought) / COUNT(*), 1) AS conversion_pct
FROM flagged
GROUP BY variant
ORDER BY variant;
```

Wrong: the purchase must be "at or after their **first exposure**", which the conventions define
by time ("The user's assignment time is their first exposure"). Exposure ids rise with
`exposed_at` in every test. Same caveat as G-3: `_domains/product-analytics.md` says only
"Exposure ids from 1"; if ids are chronological by definition, skip this half of the test.

**Fix**: new `tests/08-which-exposure-is-first.sql`. It also covers the chunk 18 seed (first
exposure taken over every experiment, see Group 5 seeds), which needs no domain ruling:

```sql
-- name: Which exposure is first
-- checks: The first exposure is the earliest exposed_at to upgrade_page_annual: not the lowest exposure_id, and not an earlier exposure to another experiment.
INSERT INTO experiment_exposures VALUES
    (1001, 91, 'upgrade_page_annual', 'control',      '2025-06-05 09:00:00'),
    (1002, 91, 'upgrade_page_annual', 'control',      '2025-06-03 09:00:00'),
    (1003, 92, 'search_bar_redesign', 'control',      '2025-06-01 08:00:00'),
    (1004, 92, 'upgrade_page_annual', 'annual_first', '2025-06-03 08:00:00'),
    (1005, 93, 'upgrade_page_annual', 'annual_first', '2025-06-03 09:00:00'),
    (1006, 94, 'upgrade_page_annual', 'control',      '2025-06-03 10:00:00');

INSERT INTO events VALUES
    (1101, 91, 'upgrade_purchase', '2025-06-04 12:00:00'),
    (1102, 92, 'upgrade_purchase', '2025-06-02 12:00:00'),
    (1103, 93, 'upgrade_purchase', '2025-06-04 12:00:00');
```

Reference: `annual_first, 2, 1, 50.0`; `control, 2, 1, 50.0`. `first-exposure-by-id` gives
`control, 2, 0, 0.0`; `first-exposure-any-experiment` gives `annual_first, 2, 2, 100.0`. If
out-of-order ids are not legal, swap ids 1001 and 1002 and keep the rest.

### G-10. 0085 `group-by-name` — real, Low (close to far-fetched; rests on the domain)

```sql
-- group-by-name
SELECT MIN(s.step_no) AS step_no, s.step_name, COUNT(DISTINCT e.user_id) AS members
FROM onboarding_steps s
LEFT JOIN checklist_events e ON e.step_no = s.step_no AND e.action = 'completed'
GROUP BY s.step_name
ORDER BY 1;
```

Wrong: "One row for every step in `onboarding_steps`." Two steps with one name would merge. The
social conventions don't say step names are unique, but nothing suggests a repeat either; Postgres
forces the `MIN`, so few learners would get here. Listed because one small test also catches
G-48 (`ORDER BY step_no::text`): no test has more than 8 steps.

**Fix (optional)**: new `tests/09-more-than-nine-steps.sql`:

```sql
-- name: More than nine steps
-- checks: A checklist of eleven steps comes back in number order (step 10 after step 9, not after step 1), and two steps that share a name stay separate rows.
INSERT INTO onboarding_steps VALUES
    (1,  'Verify your email'),
    (2,  'Add a profile photo'),
    (3,  'Pick your hobbies'),
    (4,  'Join a community'),
    (5,  'Follow three members'),
    (6,  'Like a post'),
    (7,  'Write your first post'),
    (8,  'Reply to someone'),
    (9,  'Join a community'),
    (10, 'Add your town'),
    (11, 'Invite a friend');

INSERT INTO checklist_events VALUES
    (1407001, 4701, 1,  'completed', '2025-09-01 08:00:00'),
    (1407002, 4701, 4,  'completed', '2025-09-01 08:05:00'),
    (1407003, 4701, 10, 'completed', '2025-09-02 19:00:00'),
    (1407004, 4702, 1,  'completed', '2025-09-03 12:00:00'),
    (1407005, 4702, 9,  'completed', '2025-09-03 12:10:00'),
    (1407006, 4702, 11, 'dismissed', '2025-09-03 12:11:00'),
    (1407007, 4703, 10, 'completed', '2025-09-04 07:30:00'),
    (1407008, 4703, 4,  'completed', '2025-09-04 07:45:00');
```

Reference: steps 1 to 11 in order with members 2, 0, 0, 2, 0, 0, 0, 0, 1, 2, 0. `group-by-name`
returns 10 rows (`4, Join a community, 3`); `order-by-text` puts 10 and 11 after 1. If a repeated
name is judged not legal, rename step 9 and keep the test for the order.

## Correct answers (16, no test needed)

| Id | Problem | Candidate | Change from the reference | Why it is right |
|---|---|---|---|---|
| G-11 | 0086 | `pct-two-step-rounding` | `ROUND(ROUND(started::numeric / referrals, 3) * 100, 1)` | rounding the ratio at 3 places is the same cut as the percentage at 1 |
| G-12 | 0088 | `float-rate` | float division, `::numeric`, then `ROUND(…, 1)` | same reasoning as A-15 |
| G-13 | 0088 | `typeof-scalar-only` | `jsonb_typeof` in number/boolean, or a non-blank string | answers are numbers, strings or booleans; same idea as `alt/jsonb-typeof.sql` |
| G-14 | 0088 | `whitespace-regex` | answered when `value ~ '\S'` | differs only on a tab-only string; skips are "empty or only spaces" in the conventions |
| G-15 | 0088 | `trims-all-whitespace` | `btrim(value, E' \t\n\r') <> ''` | same |
| G-16 | 0089 | `case-under-ten` | `CASE WHEN num < 10 THEN '0' …` for aisles and bins | chunk 18 seed: equal for 1 to 99 (see Group 5 seeds) |
| G-17 | 0089 | `code-has-b` | final filter `code LIKE '%B%'` | only a bin piece contains a B |
| G-18 | 0089 | `kind-rank-order` | climbs from each bin, `string_agg … ORDER BY` a fixed rank of the kind | levels always come in that order, so the rank is the path order |
| G-19 | 0092 | `lag-without-tiebreak-rows` | windows `ORDER BY sent_at` only | same-second messages are peers: gap 0, and the running sum's default frame gives them one number |
| G-20 | 0093 | `islands-before-clipping` | islands over every day, then counts each island's 2025 days | a spell's 2025 part is still one run of days |
| G-21 | 0094 | `float-division` | float division, `::numeric`, `ROUND(…, 2)` | as G-12 |
| G-22 | 0094 | `round-ratio-four` | `ROUND(ratio, 4) * 100` | same cut as the percentage at 2 places |
| G-23 | 0094 | `served-days-only` | join only days with `impressions > 0` | a 0-impression day has 0 clicks, so neither sum changes |
| G-24 | 0096 | `not-deactivated` | `account_status <> 'deactivated'` | the statement's own wording; two statuses |
| G-25 | 0096 | `october-inclusive-end` | October `<= '2025-11-01'` | a post at 00:00:00 on 1 November rules the member out anyway |
| G-26 | 0096 | `left-join-fanout-distinct` | `GROUP BY handle`, `COUNT(DISTINCT o.post_id)`, `HAVING COUNT(n.post_id) = 0` | handles are unique |

None is worth an `alt/`, except perhaps G-18 for 0089 (a different shape from both alts: climb,
then order the pieces by level).

## Untestable (19)

Wrong in principle, but no legal data shows it. Recommended: skip, with the explanation lines
below for the missing `ORDER BY` class.

| Id | Problem | Candidate | Change from the reference | Why no test |
|---|---|---|---|---|
| G-27 | 0085 | `no-order-by` | no final `ORDER BY` | settled class: the grouped rows come out sorted (passes reversed too) |
| G-28 | 0092 | `no-order-by` | no final `ORDER BY` | same |
| G-29 | 0092 | `no-started-at-in-order` | `ORDER BY user_a, user_b` | rows reach the sort grouped by `conversation_no`, which is start order |
| G-30 | 0095 | `no-order-by` | no final `ORDER BY` | same class; only two variant names exist |
| G-31 | 0091 | `end-235959` | `sent_at <= '2025-09-30 23:59:59'` | settled class (chunk 18): whole-second times |
| G-32 | 0096 | `end-235959` | both months end `<= '… 23:59:59'` | same |
| G-33 | 0085 | `action-like` | `LOWER(action) LIKE 'complete%'` | action is `completed` or `dismissed` |
| G-34 | 0085 | `not-dismissed-action` | `action <> 'dismissed'` | same |
| G-35 | 0087 | `future-leaving-date` | `left_on IS NULL OR left_on > CURRENT_DATE` | HR dates end in 2025, so every `left_on` is past. Same question as A-4; if A-4's future-date test is adopted for 0004, the same row works here |
| G-36 | 0087 | `completed-while-employed` | `completed_on <= CURRENT_DATE` | no future dates |
| G-37 | 0088 | `zero-as-skip` | `btrim(value) NOT IN ('', '0')` | chunk 18 seed: ratings are 1 to 5, so a 0 answer is not legal data |
| G-38 | 0088 | `lowercase-key` | `GROUP BY lower(btrim(key))` | keys are lower snake case |
| G-39 | 0090 | `no-rounding` | percentiles unrounded | positions are multiples of 0.5 and 0.1 on whole ms: never more than 1 decimal (chunk 18 note) |
| G-40 | 0090 | `round-two-places` | `ROUND(…, 2)` | same |
| G-41 | 0090 | `zero-as-timeout` | `NULLIF(load_ms, 0)` | loads are 300 ms and up |
| G-42 | 0090 | `twenty-seconds-as-timeout` | `load_ms >= 20000` as a timeout | the browser gives up at 20 s and stores NULL |
| G-43 | 0091 | `from-july-2025-on` | months 7 to 9 and `>= '2025-01-01'` | finance timestamps end in 2025 |
| G-44 | 0095 | `experiment-like` | `experiment LIKE 'upgrade_page%'` | no other experiment has that prefix |
| G-45 | 0096 | `status-any-case` | `LOWER(TRIM(account_status)) = 'active'` | statuses are lower case |

Optional lines for *Common mistakes* in `explanation.md`:

- 0085: "Leaving out `ORDER BY step_no` happens to pass, because grouping sorts the rows on the
  way; only `ORDER BY` fixes the output order."
- 0092: "`ORDER BY user_a, user_b` alone happens to pass because each pair's conversations are
  built in time order; the statement's third key, `started_at`, still belongs in the clause."
- 0095: "Without `ORDER BY variant` the two rows come back in whatever order the grouping
  produced; it happens to be alphabetical here."

## Far-fetched (4): skip

| Id | Problem | Candidate | Change from the reference | Would need |
|---|---|---|---|---|
| G-46 | 0087 | `course-prefix-match` | matches on `split_part(course_code, '-', 1)` | two courses with one prefix (the statement's `HS-200` example hints at it; no test has one) |
| G-47 | 0094 | `capped-and-2025` | join only `stat_date` in 2025 | stats from another year |
| G-48 | 0085 | `order-by-text` | `ORDER BY step_no::text` | ten or more steps (the optional G-10 test has eleven) |
| G-49 | 0096 | `order-user-id-text` | tie-break `user_id::text` | a tie between a 4-digit and a 5-digit id |

## Clean

No problem had zero passing candidates. With nothing judged real: 0089, 0090, 0093, 0094, 0096.
0093 came closest: 20 candidates, 19 caught, and the one that passed (G-20) is a correct answer.

## Caught only by the generated test (no finding)

A hand-written row would give the learner a readable diff; none is a hole today.

- 0086: `extract-day-14` (an assessment the evening before the referral day counts),
  `first-assessment-by-id`, `month-number-only` (months merged across years).
- 0087: `since-hired` (completion must be after `hired_on`), `match-by-name`,
  `distinct-name-course` (two current employees with one name).
- 0090: `timeout-users` (distinct users for `timeouts`), `distinct-values-percentiles`,
  `middle-two-integer-average`.
- 0093: `ordered-by-id` (pieces walked in `absence_id` order).
- 0094: `sum-distinct` (the A-1 habit), `weighted-average-of-daily`.
- 0096: `distinct-post-times`, `order-count-only` (no `user_id` tie-break).

## Group 5 seeds

- 0088 (finding 20), 0 as a skip: still passes (G-37). The marketing conventions give ratings as
  1 to 5, so a 0 is not legal data: untestable unless the statement adds "and so is `0`".
- 0088 (finding 20), words such as "none" as a skip: still passes (G-4), with two near
  relatives (G-5, G-6). Real, Low; one new test file catches all three without touching test 03.
- 0089 (finding 26), "two digits" past 99: still passes (G-16) and is correct, since the
  logistics conventions number aisles and bins 1 to 99. The chunk 18 wording fix ("run from 1 to
  99") would put that in the statement; no test.
- 0095 (finding 24), first exposure over every experiment: still caught only by test 07. The
  G-9 test file includes chunk 18's row for it (user 92), verified to catch it.

# Statement trims (after chunk 19)

Written 2026-12-12. Only the statement body of 12 `problem.md` files changed: front matter and
hints are byte-for-byte as they were (checked by script against copies taken before editing), and
no other file was touched. `npm run -s build:problems -- --check`: 107 problems, 0 errors,
0 warnings (the same as before).

**For Yaksh to review before these go live** (nothing is committed).

## How

Word counts are body words, the text after the front matter (output table included), measured
with `wc -w` as in chunk 17. Targets from `docs/CONTENT.md` §2: Easy 150, Medium 200, Hard 280.

Picked: the four named (0107, 0061, 0084, 0086) plus the eight furthest over target by percentage
(each 47% or more over), to stay within 12. Left out by the cap although more than ~35% over: 0091 (219,
+46%), 0027 (290, +45%), 0076 (288, +44%), 0075 (286, +43%), 0085 (215, +43%), 0052 (400, +43%),
0098 (214, +43%), 0051 (283, +42%), 0042 (283, +42%), 0073 (281, +41%), 0081, 0074 and 0072 (278,
+39%), 0096 (206, +37%), 0054 (203, +35%), 0088 (270, +35%), 0036 (378, +35%). 0055 was skipped
as asked.

For each one I read `tests/` (every `-- checks:` line), `traps/` (every first line),
`solution.sql`, and the chunk 18 and 19 notes for its id, then listed the rules the hidden tests
check before cutting. The cuts are, in order of how often they were used:

1. A bullet list of definitions that the output table repeated: the definitions now sit in the
   table (0061, 0097, and 0045's status table).
2. Sentences that the worked example already shows (0083 "counts once", 0097 ties, 0068
   "lighter one behind", 0089 "skipped level adds no piece").
3. Sentences that follow from a definition already given (0086 late assessment and early
   session, 0068 "exactly 150.00", 0095 "however much later").
4. Preamble and repeated task sentences where the opening or the table already says it.
5. Repeated output rows (`month_1`..`month_3` in 0084, the five movement columns in 0107) merged
   into one row naming each column, in order.

Every worked example and every order / "row order doesn't matter" sentence is kept. The output
tables stay.

## Summary

| Id | Problem | Level | Target | Before | After | Still over |
|---|---|---|---|---|---|---|
| 0107 | Monthly recurring revenue movements | hard | 280 | 427 | 345 | +65 (+23%) |
| 0061 | Kill feed from raw match-log lines | hard | 280 | 384 | 346 | +66 (+24%) |
| 0084 | Monthly retention triangle by join month | hard | 280 | 391 | 337 | +57 (+20%) |
| 0086 | Referral to first session, in order and on time | hard | 280 | 383 | 323 | +43 (+15%) |
| 0045 | Changes between two stock takes | medium | 200 | 353 | 274 | +74 (+37%) |
| 0090 | Page load at the median and 90th percentile | easy | 150 | 249 | 198 | +48 (+32%) |
| 0097 | Where each player sits in the season | easy | 150 | 242 | 182 | +32 (+21%) |
| 0083 | New and returning buyers each month | easy | 150 | 224 | 175 | +25 (+17%) |
| 0041 | Slow searches by entry point | easy | 150 | 222 | 186 | +36 (+24%) |
| 0089 | Full location codes for warehouse bins | medium | 200 | 295 | 268 | +68 (+34%) |
| 0095 | Conversion by experiment variant | easy | 150 | 221 | 201 | +51 (+34%) |
| 0068 | Parcels that fit on the first van | easy | 150 | 221 | 194 | +44 (+29%) |

None reaches its target. The four Hards and 0045 / 0089 stay well over because what is left is
tested rule (0061's line grammar, 0107's movement table, 0084's four definitions, 0086's three
windows, 0089's path and padding rules). The Easy ones land at 175 to 201; going further would
mean cutting the worked example or a tested sentence.

Things to look at first:

- **0107 and 0084**: the five movement columns (0107) and `month_1`, `month_2`, `month_3` (0084)
  are now one output-table row each, naming the columns in order. Revert to one row per column if
  you prefer that look (it costs about 20 and 10 words).
- **0061**: the scoring bullets are gone; `kills`, `assists`, `deaths` and `position` are defined
  in the output table, and the example now says "(kills, assists, deaths)".
- **0045**: the separate `added`/`removed`/`changed` table is now the `status` row.
- **0086**: two sentences that restated step 3 ("a referral assessed late never reaches step 3",
  "a session before the assessment doesn't count, but doesn't stop a later one") are gone; the step
  3 definition still says both.

## 0107 Monthly recurring revenue movements (hard, target 280): 427 → 345

File: `problems/0107-monthly-recurring-revenue-movements/problem.md`.

Still 65 over: the five-row movement table carries the whole spec and no row can go. Cut: the separate pence example (`599` is £5.99), the separate sentence on upgrade charges (now a parenthesis on the MRR rule), the five one-row-each movement columns (now one row naming all five), and the closing "whole number" line folded into the last paragraph.

**Tested rules kept, and where they now sit:**

- Work per viewer: a plan change or comeback starts a new subscription (test 05, trap `subscriptions-not-viewers`): paragraph 2.
- Refunds (negative `amount_pence`) left out, including when finding the last month of data (test 06): paragraph 2.
- MRR = the last charge paid in the calendar month over all subscriptions, by time (tests 05, 09, 10; traps `largest-charge-of-the-month`, `last-by-subscription-id`, `sums-charges-in-the-month`): paragraph 3, "the last charge they paid in it"; the mid-month upgrade parenthesis says a month can hold two.
- 0 when nothing paid; compare with the calendar month before, not the previous paid month (tests 02, 03, 07; trap `previous-paid-month-not-calendar-month`): paragraph 3.
- December and the next January are consecutive (test 04; trap `yyyymm-minus-one`): paragraph 3, unchanged.
- Movement definitions: new only in the first charged month ever, reactivated otherwise; churn lands in the month after the last payment (tests 02, 03, 06; traps `back-after-a-gap-counted-as-new`, `churn-in-the-last-paid-month`): movement table, unchanged except `new` loses the redundant "above 0 in".
- Every month from earliest to latest charge, including empty months (test 02): last paragraph.
- `month` is a date, not a timestamp: output table.
- Contraction and churn as positive amounts; 0, not NULL: last paragraph ("never negative", "0, not blank (NULL)").
- Order by `month`, earliest first: last paragraph, unchanged.
- Worked example (1099 Nov/Dec, gap, 599 Feb): unchanged.

**Old statement:**

````markdown
Halcyon Reel's finance team reports **monthly recurring revenue** (MRR) as a bridge: last month's
MRR, plus new, expansion and reactivated MRR, minus contraction and churned MRR, gives this
month's. They want the bridge for every month of the data.

`payments` holds the charges taken on each subscription, in whole pence (`599` is £5.99).

- Changing plan, or coming back after cancelling, starts a new subscription for the same viewer,
  so work per viewer. A month can hold two charges: an upgrade is charged at once, after that
  month's renewal.
- A **refund** has a negative `amount_pence`. Leave refunds out entirely, including when finding
  the last month of data.

A viewer's **MRR for a calendar month** is the last charge they paid in it, over all their
subscriptions, or 0 if they paid nothing. Compare it with their MRR in the calendar month before
(December and the next January are consecutive):

| Movement | When | Amount |
|---|---|---|
| new | above 0 in the viewer's first month with a charge, ever | this month's MRR |
| expansion | above 0 in both months, and higher this month | the increase |
| contraction | above 0 in both months, and lower this month | the decrease |
| churned | above 0 last month, 0 this month | last month's MRR |
| reactivated | 0 last month, above 0 this month, and not the viewer's first month with a charge | this month's MRR |

For example, a viewer charged 1099 on 5 November and 5 December, nothing in January, and 599 on
18 February adds 1099 to November's new MRR, 1099 to January's churned MRR and 599 to February's
reactivated MRR.

Report every month from the month of the earliest charge to the month of the latest charge, both
included, even a month in which nothing happened.

| Column | Meaning |
|---|---|
| `month` | the first day of the month, as a date, not a timestamp |
| `new_mrr` | the total of that month's new amounts |
| `expansion_mrr` | the total increase |
| `contraction_mrr` | the total decrease, as a positive number |
| `churned_mrr` | the total MRR lost to churn, as a positive number |
| `reactivated_mrr` | the total MRR of reactivated viewers |
| `closing_mrr` | the total MRR of all viewers that month |

Every amount is a whole number of pence, and a movement with nothing in it is 0, not blank
(NULL). One row per month. Order by `month`, earliest first.
````

**New statement:**

````markdown
Halcyon Reel's finance team wants a **monthly recurring revenue** (MRR) bridge for every month of
the data: last month's MRR, plus new, expansion and reactivated MRR, minus contraction and churned
MRR, gives this month's.

`payments` holds each subscription's charges in pence. Changing plan, or coming back after
cancelling, starts a new subscription for the same viewer, so work per viewer. A **refund** has a
negative `amount_pence`: leave refunds out entirely, including when finding the last month of
data.

A viewer's **MRR for a calendar month** is the last charge they paid in it, over all their
subscriptions (an upgrade adds a second charge mid-month), or 0 if they paid nothing. Compare it
with their MRR in the calendar month before (December and the next January are consecutive):

| Movement | When | Amount |
|---|---|---|
| new | the viewer's first month with a charge, ever | this month's MRR |
| expansion | above 0 in both months, and higher this month | the increase |
| contraction | above 0 in both months, and lower this month | the decrease |
| churned | above 0 last month, 0 this month | last month's MRR |
| reactivated | 0 last month, above 0 this month, and not the viewer's first month with a charge | this month's MRR |

For example, a viewer charged 1099 on 5 November and 5 December, nothing in January, and 599 on
18 February adds 1099 to November's new MRR, 1099 to January's churned MRR and 599 to February's
reactivated MRR.

| Column | Meaning |
|---|---|
| `month` | the first day of the month, as a date, not a timestamp |
| `new_mrr`, `expansion_mrr`, `contraction_mrr`, `churned_mrr`, `reactivated_mrr` | the month's total for each movement |
| `closing_mrr` | the total MRR of all viewers that month |

One row per month from the earliest charge's month to the latest's, including months in which
nothing happened. Amounts are in pence, never negative, and 0, not blank (NULL), when there are
none. Order by `month`, earliest first.
````

## 0061 Kill feed from raw match-log lines (hard, target 280): 384 → 346

File: `problems/0061-kill-feed-from-match-log/problem.md`.

Still 66 over: the kill-line grammar (every piece of it is tested by test 10 and the chunk 19 traps) and the code block can't shrink. Cut: the four-bullet scoring list, which repeated the output table; the definitions now live in the table. Also the system-line example and some preamble.

**Tested rules kept, and where they now sit:**

- Whole-line match, start and end anchored (tests 03, 04, 10; traps `no-line-anchors`, `no-start-anchor`, `trailing-space-allowed`): paragraph 2, "as the **whole line**", unchanged.
- Clock `[mm:ss]` and a space; ` eliminated `; optional ` with ` weapon of one or more lower-case words; optional ` (assist: …)`; weapon before assist (tests 02, 10; traps `weapon-letters-and-spaces`, `split-part-fields`): paragraph 2 and the code block, unchanged.
- Chat lines (which can mention eliminations), system lines and cut-off lines ignored (tests 03, 04, 10): paragraph 3.
- Handles are letters, digits and underscores (trap `handles-any-non-space`): paragraph 4.
- Handles not case-sensitive; output lower case (test 06; trap `case-sensitive`): paragraph 4 and `handle` row.
- Fall: no kill, a death; never has an assist (test 05; trap `falls-as-kills`): paragraph 4 (definition) and the `kills` / `deaths` rows ("falls excluded" / "falls included").
- Score every player named as killer, victim or assister (test 08; trap `killers-only`): paragraph 5.
- Assists are not kills (trap `assists-as-kills`): `kills` and `assists` rows.
- Position: kills then assists, ties share and skip (1, 2, 2, 4), from 1 in each match (test 07; trap `rank-kills-only`): `position` row.
- A match with no kill lines has no rows (test 04): last paragraph.
- Order by `match_id`, `position`, `handle`: last paragraph, unchanged.
- Worked example (Ana/Bex/Cyd): paragraph 5, now labelled "(kills, assists, deaths)" since the bullet list it used to follow is gone.

**Old statement:**

````markdown
Gravelpine Games' arena servers write a plain-text log of every match, one row of `match_log`
per line. The esports team wants a scoreboard for each match, built straight from those logs.

The lines that matter are **kill lines**. A kill line is, as the **whole line**: the match clock
`[mm:ss]` and a space; the killer's handle, ` eliminated `, the victim's handle; then optionally
` with ` and a weapon of one or more lower-case words; then optionally ` (assist: `, the
assister's handle and `)`. When both appear, the weapon comes first:

```text
[04:05] Moss eliminated Kito with throwing axe (assist: Wren_3)
```

Every other line is ignored: system lines (`[00:00] match start`), chat lines
(`[mm:ss] handle: message`, whose message can mention eliminations too), and lines the logger
cut off part-way.

Handles are letters, digits and underscores, and are not case-sensitive: `Vex_7` and `VEX_7`
are one player. A **fall** is a kill line whose killer and victim are the same player: a death
for them and a kill for nobody. A fall never has an assist.

For each match, score every player named in at least one kill line, as killer, victim or
assister:

- `kills`: kill lines with them as the killer, falls excluded;
- `assists`: kill lines with them as the assister;
- `deaths`: kill lines with them as the victim, falls included;
- `position`: by `kills`, most first, then by `assists`, most first. Players equal on both share
  a position, and the next position skips past them (1, 2, 2, 4).

For example, a match whose only kill lines are `[01:00] Ana eliminated Bex (assist: Cyd)`,
`[02:00] bex eliminated cyd` and `[03:00] Cyd eliminated CYD with lava` gives `ana` 1, 0, 0 and
`bex` 1, 0, 1, both in position 1, and `cyd` 0, 1, 2 in position 3.

| Column | Meaning |
|---|---|
| `match_id` | the match |
| `handle` | the player's handle, in lower case |
| `kills` | their kills |
| `assists` | their assists |
| `deaths` | their deaths |
| `position` | their place, starting at 1 in every match |

One row per match and player named in its kill lines; a match with no kill lines has no rows.
Order by `match_id`, then `position`, then `handle`, all ascending.
````

**New statement:**

````markdown
Gravelpine Games' arena servers log each match as plain text, one row of `match_log` per line.
The esports team wants a scoreboard for each match, built straight from those logs.

Only **kill lines** count. A kill line is, as the **whole line**: the match clock `[mm:ss]` and a
space; the killer's handle, ` eliminated `, the victim's handle; then optionally ` with ` and a
weapon of one or more lower-case words; then optionally ` (assist: `, the assister's handle and
`)`. When both appear, the weapon comes first:

```text
[04:05] Moss eliminated Kito with throwing axe (assist: Wren_3)
```

Every other line is ignored: system lines, chat lines (`[mm:ss] handle: message`, whose message
can mention eliminations too), and lines the logger cut off part-way.

Handles are letters, digits and underscores, and are not case-sensitive: `Vex_7` and `VEX_7` are
one player. A **fall** is a kill line whose killer and victim are the same player; it never has
an assist.

Score every player named in at least one of a match's kill lines, as killer, victim or assister.
For example, a match whose only kill lines are `[01:00] Ana eliminated Bex (assist: Cyd)`,
`[02:00] bex eliminated cyd` and `[03:00] Cyd eliminated CYD with lava` gives `ana` 1, 0, 0 and
`bex` 1, 0, 1 (kills, assists, deaths), both in position 1, and `cyd` 0, 1, 2 in position 3.

| Column | Meaning |
|---|---|
| `match_id` | the match |
| `handle` | the player's handle, in lower case |
| `kills` | kill lines with them as the killer, falls excluded |
| `assists` | kill lines with them as the assister |
| `deaths` | kill lines with them as the victim, falls included |
| `position` | by `kills`, most first, then by `assists`, most first, from 1 in each match; players level on both share a position and the next one skips (1, 2, 2, 4) |

One row per match and player; a match with no kill lines has no rows. Order by `match_id`, then
`position`, then `handle`, all ascending.
````

## 0084 Monthly retention triangle by join month (hard, target 280): 391 → 337

File: `problems/0084-retention-triangle-by-join-month/problem.md`.

Still 57 over: four definitions (join month, month k, active, cut-off/observable) each carry a tested rule. Cut: the separate task sentence (the opening already states it), "Days don't matter" (the 31 Jan / 1 Feb example shows it), the three `month_1`..`month_3` rows (now one row), and a shorter worked example.

**Tested rules kept, and where they now sit:**

- A session belongs to the month its `started_at` falls in (test 03): paragraph 2.
- Guest sessions NULL `player_id`; linked guest sessions can predate `joined_at` (test 04): paragraph 2, unchanged.
- Cohort includes players who never played (test 06; trap `cohort-of-players-who-played`): bullet 1, unchanged.
- Month k counted in calendar months with the year (test 02; trap `month-number-without-year`): bullet 2, with the 31 Jan → 1 Feb example.
- Active = a session started in that month at or after `joined_at` (test 04; trap `sessions-before-joining-count`): bullet 3, unchanged.
- Player counts once a month (test 03; trap `counts-sessions-not-players`): "percentage of the cohort active" (players, not sessions), unchanged.
- Cut-off = date of the latest `started_at` in `sessions` only, guest sessions included; complete to the end of that day (tests 08, 10, 11; traps `cut-off-from-ended-at`, `cut-off-includes-joins`, `month-must-end-before-latest-session`): bullet 4, unchanged.
- Observable when the month's last day is on or before the cut-off date (test 07; trap `started-month-is-observable`): bullet 4 and the worked example.
- 0 when observable with nobody active, NULL when not observable (tests 05, 07; trap `missing-month-shows-null`): `month_0` row, unchanged.
- Percentage rounded to 1 decimal place; `join_month` a date: output table, unchanged.
- One row per month with a joiner; order by `join_month`: last line, unchanged.

**Old statement:**

````markdown
Gravelpine Games wants a **retention triangle**: for the players who joined in each calendar
month, the share who played in that month and in each of the three months after it.

`sessions` has one row each time someone opens the game; a session belongs to the month its
`started_at` falls in. **Guest sessions** have a blank (NULL) `player_id`. When a guest makes an
account, their guest sessions are linked to it, so a player can have sessions that started before
their `joined_at`.

- A player's **join month** is the calendar month of their `joined_at`. Every player is in their
  join month's cohort, including players who never played.
- **Month k**, for k from 0 to 3, is the calendar month k months after the join month; month 0 is
  the join month itself. Days don't matter: joining on 31 January and playing on 1 February is
  month 1.
- A player is **active** in month k when at least one of their sessions started in that month, at
  or after their `joined_at`.
- The **cut-off date** is the date of the latest `started_at` in `sessions`, guest sessions
  included. The data is complete to the end of that day. Month k of a cohort is **observable**
  when its last day is on or before the cut-off date.

For example, take a November 2024 cohort whose latest session in the data starts at 08:00 on 31
January 2025. Its month 2 is January 2025, and it is observable. Had that latest session started
at 23:59 on 30 January, month 2 would be blank.

For each join month, report the cohort's size and the share of it active in months 0 to 3.

| Column | Meaning |
|---|---|
| `join_month` | the first day of the join month, as a date, not a timestamp |
| `cohort_size` | the number of players who joined that month |
| `month_0` | the percentage of the cohort active in month 0, rounded to 1 decimal place; 0 when it is observable and nobody played; blank (NULL) when it is not observable |
| `month_1` | the same for month 1 |
| `month_2` | the same for month 2 |
| `month_3` | the same for month 3 |

One row per month in which at least one player joined. Order by `join_month`, earliest first.
````

**New statement:**

````markdown
Gravelpine Games wants a **retention triangle**: for the players who joined in each calendar
month, the share who played in that month and in each of the three months after it.

`sessions` has one row each time someone opens the game, counted in the month its `started_at`
falls in. **Guest sessions** have a blank (NULL) `player_id`. When a guest makes an account,
their guest sessions are linked to it, so a player can have sessions that started before their
`joined_at`.

- A player's **join month** is the calendar month of their `joined_at`. Every player is in their
  join month's cohort, including players who never played.
- **Month k**, for k from 0 to 3, is the calendar month k months after the join month: joining
  on 31 January and playing on 1 February is month 1.
- A player is **active** in month k when at least one of their sessions started in that month, at
  or after their `joined_at`.
- The **cut-off date** is the date of the latest `started_at` in `sessions`, guest sessions
  included; the data is complete to the end of that day. Month k of a cohort is **observable**
  when its last day is on or before the cut-off date.

For example, if the latest session starts at 08:00 on 31 January 2025, a November 2024 cohort's
month 2 (January) is observable; had it started at 23:59 on 30 January, month 2 would be blank.

| Column | Meaning |
|---|---|
| `join_month` | the first day of the join month, as a date, not a timestamp |
| `cohort_size` | the number of players who joined that month |
| `month_0` | the percentage of the cohort active in month 0, rounded to 1 decimal place; 0 when it is observable and nobody played; blank (NULL) when it is not observable |
| `month_1`, `month_2`, `month_3` | the same for months 1, 2 and 3 |

One row per month in which at least one player joined. Order by `join_month`, earliest first.
````

## 0086 Referral to first session, in order and on time (hard, target 280): 383 → 323

File: `problems/0086-referral-to-first-session-on-time/problem.md`.

Still 43 over. Cut: "one without a referral is ignored" (each referral only has the appointments with its own `referral_id`), "A referral assessed late never reaches step 3, however soon…" (step 3 starts "it reached step 2"), "A session before the assessment doesn't count, but doesn't stop a later one" ("has a `physio_session` strictly later than the assessment" says both), and the "For each referral month, count…" sentence (the table says it). The bullets became one paragraph.

**Tested rules kept, and where they now sit:**

- Each referral counts on its own, not each patient (test 02; trap `counts-patients`): paragraph 2.
- An appointment belongs to the referral in its `referral_id`: paragraph 2 ("has only the appointments with its `referral_id`").
- Only `completed` (test 03; trap `any-status`): paragraph 2.
- Only `physio_assessment` and `physio_session` (test 10, chunk 19 G-8; trap `any-other-visit-is-a-session`): paragraph 2.
- Calendar days, whatever the time of day (test 04; traps `fourteen-days-to-midnight`, `day-15-at-midnight-in-time`, `day-29-at-midnight-in-time`): paragraph 2, unchanged.
- Assessment dated from the referral day to 14 days after, both included; one before the referral doesn't count (tests 04, 05; trap `steps-in-any-order`): step 2, unchanged.
- Earliest in-time assessment; a later one never restarts the clock (test 06; trap `clock-restarts-at-reassessment`): step 2, unchanged.
- Step 3 needs step 2 (test 07; trap `late-assessment-still-starts`): step 3, "it reached step 2".
- Session strictly later than the assessment's time, not at the same moment (test 08, chunk 18; trap `session-at-the-same-moment`): step 3, unchanged.
- Session dated at most 28 days after the assessment's date (test 04): step 3, unchanged.
- Referral month from `referred_on`, whenever the appointments were: paragraph after the example, unchanged.
- `started_pct` rounded to 1 decimal place; `referral_month` a date; order by `referral_month`: output table and last line, unchanged.
- Worked example (3 March / 10 March): unchanged.

**Old statement:**

````markdown
Willowbank Health's physiotherapy service promises referred patients an **assessment within 14
days** of the referral and **sessions starting within 28 days** of that assessment. The service
manager wants a monthly funnel of how many referrals got through each step, in order and on time.

- Each referral is tracked and counted on its own, even when a patient is referred more than
  once. An appointment belongs to the referral in its `referral_id`; one without a referral is
  ignored.
- Only appointments with status `completed` count, and only the visit types
  `physio_assessment` and `physio_session`.
- Days are calendar days, whatever the time of day.

For each referral, using only its own completed appointments:

1. **Referred**: every referral.
2. **Assessed in time**: it has a `physio_assessment` dated from the referral day to 14 days
   after it, both days included. The earliest of these is the referral's **assessment**; a later
   one never restarts the clock.
3. **Started in time**: it reached step 2 and has a `physio_session` strictly later than the
   assessment's time and dated at most 28 days after the assessment's date. A referral assessed
   late never reaches step 3, however soon its sessions followed. A session before the assessment
   doesn't count, but doesn't stop a later one from counting.

For example, a referral received on 3 March is assessed in time by an assessment on any day up
to 17 March, but not on 18 March. If it was assessed at 10:00 on 10 March, a session at 10:45
that day or at any time up to 7 April starts it in time; one at 09:00 on 10 March or on 8 April
does not.

A referral belongs to the calendar month of its `referred_on`, whenever its appointments took
place. For each referral month, count the referrals at each step.

| Column | Meaning |
|---|---|
| `referral_month` | the first day of the referral month, as a date, not a timestamp |
| `referrals` | referrals received that month (step 1) |
| `assessed_in_time` | how many of them reached step 2 |
| `started_in_time` | how many of them reached step 3 |
| `started_pct` | `started_in_time` as a percentage of `referrals`, rounded to 1 decimal place |

One row per month with at least one referral. Order by `referral_month`, earliest first.
````

**New statement:**

````markdown
Willowbank Health's physiotherapy service promises referred patients an **assessment within 14
days** of the referral and **sessions starting within 28 days** of that assessment. The service
manager wants a monthly funnel of how many referrals got through each step, in order and on time.

Each referral counts on its own, even when a patient is referred more than once, and has only the
appointments with its `referral_id`. Only `completed` appointments of type `physio_assessment` or
`physio_session` count. Days are calendar days, whatever the time of day. The steps, for each referral:

1. **Referred**: every referral.
2. **Assessed in time**: it has a `physio_assessment` dated from the referral day to 14 days
   after it, both days included. The earliest of these is the referral's **assessment**; a later
   one never restarts the clock.
3. **Started in time**: it reached step 2 and has a `physio_session` strictly later than the
   assessment's time and dated at most 28 days after the assessment's date.

For example, a referral received on 3 March is assessed in time by an assessment on any day up
to 17 March, but not on 18 March. If it was assessed at 10:00 on 10 March, a session at 10:45
that day or at any time up to 7 April starts it in time; one at 09:00 on 10 March or on 8 April
does not.

A referral belongs to the calendar month of its `referred_on`, whenever its appointments took
place.

| Column | Meaning |
|---|---|
| `referral_month` | the first day of the referral month, as a date, not a timestamp |
| `referrals` | referrals received that month (step 1) |
| `assessed_in_time` | how many of them reached step 2 |
| `started_in_time` | how many of them reached step 3 |
| `started_pct` | `started_in_time` as a percentage of `referrals`, rounded to 1 decimal place |

One row per month with at least one referral. Order by `referral_month`, earliest first.
````

## 0045 Changes between two stock takes (medium, target 200): 353 → 274

File: `problems/0045-stock-take-changes/problem.md`.

Still 74 over: two data rules, the code-cleaning rule and a three-item example. Cut: the `added`/`removed`/`changed` table (now the `status` row of the output table), "Compare the two stock takes item by item", "(several shelves, or several boxes)", "(gloves, masks, dressings and so on)".

**Tested rules kept, and where they now sit:**

- Codes match after trimming both ends and ignoring case (test 02; trap `no-trim`): bullet 1, unchanged.
- Reported trimmed and in capitals (test 02): `item_code` row, unchanged.
- Quantity = total of all the item's lines, whatever the shelf (test 04; trap `compares-lines`): bullet 2.
- Two identical lines both count (test 05; trap `union-drops-repeats`): bullet 2, "even two lines that look identical".
- Blank quantity = 0 and still puts the item on that stock take (test 03; traps `blank-not-zero`, `not-equal-misses-blank`): bullet 3.
- added / removed / changed definitions (test 06; traps `except-backwards`, `inner-by-where`): `status` row.
- Same total on both is left out (test 07): paragraph after the bullets.
- NULL previous/current quantity for added/removed: output table, unchanged.
- Row order doesn't matter: last line.
- Worked example (DRS-31, TAP-81, ICE-70): unchanged.

**Old statement:**

````markdown
Once a month, someone at Willowbank Health's Harbour Road clinic counts the consumables in the
supply room (gloves, masks, dressings and so on) and types each line of the sheet into a table.
The practice manager wants to see what changed between the previous stock take and the latest.

`previous_count` and `latest_count` have the same columns: one row per line of the sheet.

- **Codes are typed by hand.** Two codes are the same item when they match after removing spaces
  at either end and ignoring letter case: `' glv-02'` and `'GLV-02 '` are both `GLV-02`.
- **An item can have several lines** in one stock take (several shelves, or several boxes). Its
  quantity is the total of all its lines, even two lines that look identical. Shelves don't
  matter otherwise.
- **A blank quantity** (NULL) means none were found. It counts as 0, and the line still puts the
  item on that stock take.

Compare the two stock takes item by item and label each difference:

| `status` | When |
|---|---|
| `added` | the item has lines on the latest stock take but not on the previous one |
| `removed` | the item has lines on the previous stock take but not on the latest one |
| `changed` | the item is on both, with different totals |

An item on both with the same total is left out. For example, `DRS-31` counted as 40 and 15 on
two shelves last time and as 55 now is unchanged; `TAP-81` counted as 4 last time and as 4 and 5
now is `changed`, from 4 to 9; `ICE-70` counted as 6 last time and left blank now is `changed`,
from 6 to 0.

| Column | Meaning |
|---|---|
| `item_code` | the code, trimmed and in capitals |
| `status` | `added`, `removed` or `changed` |
| `previous_quantity` | its total on the previous stock take; blank (NULL) when `added` |
| `current_quantity` | its total on the latest stock take; blank (NULL) when `removed` |

One row per added, removed or changed item. Row order doesn't matter.
````

**New statement:**

````markdown
Willowbank Health's Harbour Road clinic counts the consumables in its supply room once a month
and types each line of the count sheet into a table. The practice manager wants to see what
changed between the previous stock take and the latest.

`previous_count` and `latest_count` have one row per line of the sheet.

- **Codes are typed by hand.** Two codes are the same item when they match after removing spaces
  at either end and ignoring letter case: `' glv-02'` and `'GLV-02 '` are both `GLV-02`.
- An item's quantity is the **total of all its lines** on that stock take, even two lines that
  look identical, whatever their shelf.
- A **blank quantity** (NULL) counts as 0, and the line still puts the item on that stock take.

An item on both stock takes with the same total is left out. For example, `DRS-31` counted as 40
and 15 last time and as 55 now is unchanged; `TAP-81` counted as 4 last time and as 4 and 5 now
is `changed`, from 4 to 9; `ICE-70` counted as 6 last time and left blank now is `changed`, from
6 to 0.

| Column | Meaning |
|---|---|
| `item_code` | the code, trimmed and in capitals |
| `status` | `added` (on the latest stock take only), `removed` (on the previous one only) or `changed` (on both, with different totals) |
| `previous_quantity` | its total on the previous stock take; blank (NULL) when `added` |
| `current_quantity` | its total on the latest stock take; blank (NULL) when `removed` |

One row per added, removed or changed item. Row order doesn't matter.
````

## 0090 Page load at the median and 90th percentile (easy, target 150): 249 → 198

File: `problems/0090-page-load-median-and-p90/problem.md`.

Still 48 over: the interpolation rule plus its example take about 80 words, and the rule is what the tests check (test 02; trap `percentile-disc`). Cut: the release cadence, the task sentence (the table says it), "0 timed loads" for an all-timeout release (follows from the count).

**Tested rules kept, and where they now sit:**

- NULL `load_ms` is a timeout: counted on its own, left out of the percentiles (tests 03, 04; traps `timeouts-as-zero`, `count-star-timed`, `timeouts-filtered-in-where`): paragraph 2.
- Interpolated percentiles at position 1 plus p times (n minus 1) (tests 02, 05, 06; traps `percentile-disc`, `average-as-median`): paragraph 3, unchanged.
- Rounded to 1 decimal place (trap `cast-to-whole-ms`): `median_ms` and `p90_ms` rows.
- An all-timeout release still has a row, with blank (NULL) percentiles (test 04): last line.
- Row order doesn't matter: last line.
- Worked example (500…2,000 ms → 750.0 / 1450.0): unchanged.

**Old statement:**

````markdown
Fieldnote's web team ships a release every couple of weeks and checks that none of them made the
app slower to open, by its **median** load time and its **90th percentile**.

Each row of `page_loads` is one opening of the app; `load_ms` is how long the page took to become
usable. A blank (NULL) `load_ms` is a **timeout**: it is counted on its own and left out of the
percentiles.

For each release, count its timed loads and timeouts, and find the median and 90th percentile of
its timed loads. Percentiles interpolate: with the n timed loads sorted fastest first, the p-th
percentile sits at position 1 plus p times (n minus 1), and a position between two loads takes
that share of the gap. For example, loads of 500, 600, 700, 800, 900 and 2,000 ms have a median
of 750.0 (position 3.5) and a 90th percentile of 1450.0 (position 5.5).

| Column | Meaning |
|---|---|
| `release` | the release |
| `timed_loads` | loads of this release with a `load_ms` |
| `timeouts` | loads of this release that timed out |
| `median_ms` | the median of its timed loads in ms, rounded to 1 decimal place |
| `p90_ms` | the 90th percentile of its timed loads in ms, rounded to 1 decimal place |

One row per release with at least one load. A release whose loads all timed out has 0 timed
loads and blank (NULL) percentiles. Row order doesn't matter.
````

**New statement:**

````markdown
Fieldnote's web team checks that no release made the app slower to open, by its **median** and
**90th percentile** load time.

Each row of `page_loads` is one opening of the app. A blank (NULL) `load_ms` is a **timeout**:
count it on its own and leave it out of the percentiles.

Percentiles interpolate: with a release's n timed loads sorted fastest first, the p-th percentile
sits at position 1 plus p times (n minus 1), and a position between two loads takes that share of
the gap. For example, loads of 500, 600, 700, 800, 900 and 2,000 ms have a median of 750.0
(position 3.5) and a 90th percentile of 1450.0 (position 5.5).

| Column | Meaning |
|---|---|
| `release` | the release |
| `timed_loads` | its loads with a `load_ms` |
| `timeouts` | its loads that timed out |
| `median_ms` | the median of its timed loads in ms, rounded to 1 decimal place |
| `p90_ms` | the 90th percentile of its timed loads, rounded the same way |

One row per release with at least one load; one whose loads all timed out has blank (NULL)
percentiles. Row order doesn't matter.
````

## 0097 Where each player sits in the season (easy, target 150): 242 → 182

File: `problems/0097-season-standing-by-region/problem.md`.

Cut: the second quoted screen line, the two-bullet definitions (now in the output table), "Players on the same rating are not below each other" ("rated lower" says it and the example shows it: the two 1200s get 1 in 3).

**Tested rules kept, and where they now sit:**

- Season 2503 only (tests 01, 02, 04; trap `every-season`): paragraph 2 and the table rows ("rated in 2503").
- Higher rating is better (trap `highest-first`): paragraph 2.
- Within the player's own region (trap `no-partition-by-region`): opening and both share rows.
- share_below: of the other players, the fraction rated lower; ties not below (tests 03, 04, 05; traps `row-number-splits-ties`, `functions-swapped`): `share_below` row and the example.
- A player alone in their region gets 0 (test 02; trap `divides-by-zero-for-one-player`): `share_below` row.
- share_at_or_below: of all the region's players, themselves included: `share_at_or_below` row.
- Fractions 0 to 1, not percentages, not rounded (chunk 18: rounding to 6 places fails): paragraph after the table, unchanged.
- Row order doesn't matter: last line.
- Worked example (1000, 1200, 1200, 1500): unchanged.

**Old statement:**

````markdown
Gravelpine Games is closing ranked season **2503**, and each player's end-of-season screen will
say where they finished **within their own region**: "you finished above 75% of the other players
in Europe" and "80% of Europe finished at or below you".

`season_ratings` holds several seasons; only 2503 counts here. A higher `rating` is better, and
each player's `region` is in `players`.

For each player rated in 2503, compare them with the players of their region rated in 2503:

- `share_below`: of the **other** players in the region, the fraction rated lower. Players on the
  same rating are not below each other. A player alone in their region gets 0.
- `share_at_or_below`: of **all** the region's players, themselves included, the fraction rated
  at or below them.

Both are fractions from 0 to 1, not percentages, and are not rounded. For example, in a region
of four players rated 1000, 1200, 1200 and 1500, each player on 1200 has a share below of 1 in 3
(0.333…) and a share at or below of 3 in 4 (0.75).

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `region` | their region |
| `rating` | their 2503 rating |
| `share_below` | the fraction of the other players in their region rated lower |
| `share_at_or_below` | the fraction of their region's players rated at or below them |

One row per player rated in season 2503. Row order doesn't matter.
````

**New statement:**

````markdown
Gravelpine Games is closing ranked season **2503**, and each player's end-of-season screen will
say where they finished **within their own region**: "you finished above 75% of the other players
in Europe".

`season_ratings` holds several seasons; only 2503 counts here. A higher `rating` is better.

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `region` | their region, from `players` |
| `rating` | their 2503 rating |
| `share_below` | of the **other** players in their region rated in 2503, the fraction rated lower; 0 for a player alone in their region |
| `share_at_or_below` | of **all** their region's players rated in 2503, themselves included, the fraction rated at or below them |

Both shares are fractions from 0 to 1, not percentages, and are not rounded. For example, in a
region of four players rated 1000, 1200, 1200 and 1500, each player on 1200 has a share below of
1 in 3 (0.333…) and a share at or below of 3 in 4 (0.75).

One row per player rated in season 2503. Row order doesn't matter.
````

## 0083 New and returning buyers each month (easy, target 150): 224 → 175

File: `problems/0083-new-and-returning-buyers-each-month/problem.md`.

Cut: "counts once that month however many orders" (the example shows it: two January orders, one returning buyer), "taken over all their orders" ("first-ever", with the data going back to 2023 and the November 2024 example), the explicit 00:00 to 00:00 window (now "calendar month of 2025"), and the task sentence.

**Tested rules kept, and where they now sit:**

- First order taken over all time, not just 2025 (test 02; trap `first-order-in-window`): "first-ever order", "The orders go back to 2023", and the November 2024 example.
- A buyer counts once per month (test 03; trap `count-orders`): "at least one order in it" and the example (two January orders = one buyer).
- A new buyer is not also returning in their first month (test 03; trap `classify-each-order`): worked example, unchanged.
- Whole calendar months of 2025, including late on 31 December (test 04; trap `between-drops-last-day`): last line, "calendar month of 2025".
- 0 shown, not the month dropped; month with no orders has no row (test 05; trap `join-two-counts`): table rows ("0 if none") and last line.
- `order_month` a date; order by `order_month`: output table and last line, unchanged.

**Old statement:**

````markdown
Lantern & Loom's marketing team wants to know, month by month through 2025, how many of its
buyers were **new** to the shop and how many were **coming back**. The orders go back to 2023.

A customer is a **buyer** in a calendar month if they placed at least one order in it, and counts
once that month however many orders they placed. A buyer is **new** in the month of their
first-ever order, taken over all their orders, and **returning** in every later month. The report
covers orders from 00:00 on 1 January 2025 up to, but not including, 00:00 on 1 January 2026.

Count each month's new and returning buyers. For example, a customer who first ordered in
November 2024 and orders twice in January 2025 is one returning buyer in January. A customer
whose first two orders are both in January 2025 is one new buyer there, and not also a
returning one.

| Column | Meaning |
|---|---|
| `order_month` | the first day of the month, as a date, not a timestamp |
| `new_buyers` | new buyers that month; 0 if none |
| `returning_buyers` | returning buyers that month; 0 if none |

One row per month of 2025 with at least one order; a month with no orders has no row. Order by
`order_month`, earliest first.
````

**New statement:**

````markdown
Lantern & Loom's marketing team wants to know, for each month of 2025, how many of its buyers
were **new** to the shop and how many were **coming back**. The orders go back to 2023.

A customer is a **buyer** in a calendar month if they placed at least one order in it. A buyer is
**new** in the month of their first-ever order and **returning** in every later month. For
example, a customer who first ordered in November 2024 and orders twice in January 2025 is one
returning buyer in January. A customer whose first two orders are both in January 2025 is one new
buyer there, and not also a returning one.

| Column | Meaning |
|---|---|
| `order_month` | the first day of the month, as a date, not a timestamp |
| `new_buyers` | new buyers that month; 0 if none |
| `returning_buyers` | returning buyers that month; 0 if none |

One row per calendar month of 2025 with at least one order. Order by `order_month`, earliest
first.
````

## 0041 Slow searches by entry point (easy, target 150): 222 → 186

File: `problems/0041-slow-searches-by-entry-point/problem.md`.

Cut: the three-bullet layout around the JSON (now one paragraph), "Other event types have their own properties, some with a `latencyMs` too" (now "whatever other event types hold"), "(its counts are then 0)", and some "of them"s in the table.

**Tested rules kept, and where they now sit:**

- Only `search` events, by `event_type`, even when others have `source` or `latencyMs` (test 08; traps `searches-by-source-key`, `searches-by-source-values`): paragraph 2, first sentence.
- `latencyMs` may be a JSON string of digits meaning that number (test 03; traps `jsonb-comparison`, `text-comparison`): paragraph 2.
- JSON null or a missing key = not timed; so 0 is timed (tests 04, 07; traps `json-null-counted`, `timed-means-positive`, `coalesce-latency-to-zero`): paragraph 2, unchanged.
- Slow = 1000 ms or more (test 05): paragraph 2, unchanged.
- `source` as plain text (trap `source-as-jsonb`): `source` row, unchanged.
- Untimed searches still count in `searches`; a source with none timed still has a row (test 04; trap `untimed-filtered-out`): `searches` row and last line.
- Row order doesn't matter: last line.
- Worked example (420, 960, null, no key, 2750): unchanged.

**Old statement:**

````markdown
Fieldnote's search team thinks search feels slower from some places in the app than others. A
search starts from one of three entry points: `toolbar`, `command_bar` or `quick_open`.

`events.properties` is `jsonb`. For a `search` event it looks like
`{"source": "toolbar", "latencyMs": 420, "resultCount": 6}`:

- `source`, the entry point, is always there.
- `latencyMs` is how long the search took, in whole milliseconds. An old web build stores it as
  a JSON string of digits (`"1450"`), which means the number 1450. A JSON `null`, or no
  `latencyMs` key at all, means the search was **not timed**.

Other event types have their own properties, some with a `latencyMs` too; only `search` events
count. A search is **slow** when its latency is 1000 ms or more.

For example, `toolbar` searches with latencies of 420, 960, `null`, no key and 2750 give 5
searches, 3 timed and 1 slow.

| Column | Meaning |
|---|---|
| `source` | the entry point, as plain text (`toolbar`, not `"toolbar"`) |
| `searches` | the number of its searches, timed or not |
| `timed_searches` | how many of them have a latency |
| `slow_searches` | how many of them are slow |

One row per entry point with at least one search, even if none was timed (its counts are then
0). Row order doesn't matter.
````

**New statement:**

````markdown
Fieldnote's search team thinks search feels slower from some of the app's three entry points
(`toolbar`, `command_bar` and `quick_open`) than from others.

Only `search` events count, whatever other event types hold. Their `properties` (`jsonb`) look
like `{"source": "toolbar", "latencyMs": 420, "resultCount": 6}`, and `source`, the entry point,
is always there. `latencyMs` is the search time in whole milliseconds; an old web build stores it
as a JSON string of digits (`"1450"` means 1450). A JSON `null`, or no `latencyMs` key at all,
means the search was **not timed**. A search is **slow** when its latency is 1000 ms or more.

For example, `toolbar` searches with latencies of 420, 960, `null`, no key and 2750 give 5
searches, 3 timed and 1 slow.

| Column | Meaning |
|---|---|
| `source` | the entry point, as plain text (`toolbar`, not `"toolbar"`) |
| `searches` | its searches, timed or not |
| `timed_searches` | how many have a latency |
| `slow_searches` | how many are slow |

One row per entry point with at least one search, even if none was timed. Row order doesn't
matter.
````

## 0089 Full location codes for warehouse bins (medium, target 200): 295 → 268

File: `problems/0089-bin-location-codes/problem.md`.

Still 68 over: the tree, skipped levels, orphans and the padding rule are all tested and the code rule needs its example. Cut: "A skipped level adds no piece" (one piece per node on the path, and the example `WH3-A11-B02` shows it), and wording throughout. The "two digits" wording is kept as it was (chunk 18 finding 26, past 99, was not applied).

**Tested rules kept, and where they now sit:**

- Levels can be skipped: no zones, floor bins in an aisle (tests 02, 03; trap `fixed-five-level-joins`): bullet 1, unchanged.
- Some nodes are empty; only bins get a row (test 06; traps `leaves-not-bins`, `every-node`): bullet 1 and the last line.
- Orphaned = parent chain hits a missing node before a warehouse; left out (test 04; trap `climb-without-reaching-warehouse`): bullet 2 and the last line.
- Code runs warehouse first (test 07; trap `climb-appends-in-reverse`): paragraph 3, unchanged.
- Aisle and bin numbers two digits, others no leading zero (test 05; trap `no-zero-padding`): paragraph 3, unchanged.
- Row order doesn't matter: last line.
- Worked example (`WH3-A11-B02`): unchanged.

**Old statement:**

````markdown
Tarnway's pickers find stock by a **location code** printed on each bin, such as
`WH1-Z2-A07-S3-B12`: warehouse 1, zone 2, aisle 7, shelf 3, bin 12. The labels are being
reprinted, and the team needs the full code of every bin.

`storage_nodes` is a tree. Each node is a `warehouse`, `zone`, `aisle`, `shelf` or `bin`;
`parent_id` is the node it sits in, and `num` is its number within that parent.

- Warehouses are the only nodes with no parent. Going down, the levels come in the order
  warehouse, zone, aisle, shelf, bin, but a level can be skipped: a small warehouse has no zones,
  and a floor bin sits straight in an aisle. Some nodes have nothing in them yet.
- When a node is deleted, the rows beneath it can be left behind, pointing at a parent that no
  longer exists. A node is **orphaned** when its chain of parents hits such a missing node before
  reaching a warehouse.

A bin's code has one piece per node on the path from its warehouse down to the bin, warehouse
first, joined with `-`. A piece is the prefix for the node's kind (`WH`, `Z`, `A`, `S` or `B`)
followed by its `num`. Aisle and bin numbers are written as two digits (`A07`, `B04`); the others
have no leading zero (`S10`). A skipped level adds no piece. For example, floor bin 2 in aisle 11
of warehouse 3, which has no zones, is `WH3-A11-B02`.

Give the location code of every bin that isn't orphaned.

| Column | Meaning |
|---|---|
| `node_id` | the bin |
| `location_code` | its full location code, as text |

One row per bin that isn't orphaned; orphaned bins and nodes of other kinds have no row. Row
order doesn't matter.
````

**New statement:**

````markdown
Tarnway's pickers find stock by a **location code** printed on each bin, such as
`WH1-Z2-A07-S3-B12`: warehouse 1, zone 2, aisle 7, shelf 3, bin 12. The labels are being
reprinted, and the team needs the full code of every bin.

`storage_nodes` is a tree. Each node is a `warehouse`, `zone`, `aisle`, `shelf` or `bin`;
`parent_id` is the node it sits in, and `num` is its number within that parent.

- Only warehouses have no parent. Going down, the levels come in that order, but a level can be
  skipped: a small warehouse has no zones, and a floor bin sits straight in an aisle. Some nodes
  have nothing in them yet.
- Deleting a node can leave the rows beneath it pointing at a parent that no longer exists. A
  node is **orphaned** when its chain of parents hits such a missing node before reaching a
  warehouse.

A bin's code has one piece per node on the path from its warehouse down to the bin, warehouse
first, joined with `-`. A piece is the prefix for the node's kind (`WH`, `Z`, `A`, `S` or `B`)
followed by its `num`, with aisle and bin numbers written as two digits (`A07`, `B04`) and the
others with no leading zero (`S10`). For example, floor bin 2 in aisle 11 of warehouse 3, which
has no zones, is `WH3-A11-B02`.

| Column | Meaning |
|---|---|
| `node_id` | the bin |
| `location_code` | its full location code, as text |

One row per bin that isn't orphaned; orphaned bins and nodes of other kinds have no row. Row
order doesn't matter.
````

## 0095 Conversion by experiment variant (easy, target 150): 221 → 201

File: `problems/0095-conversion-by-experiment-variant/problem.md`.

Still 51 over. Cut: "however much later" ("at or after" says it; test 04), "other experiments play no part here" (now "only `upgrade_page_annual` exposures count"), and the "in the experiment if at least one exposure" wording.

**Tested rules kept, and where they now sit:**

- Only `upgrade_page_annual` exposures, including for the first exposure (test 08; trap `first-exposure-to-any-experiment`): paragraph 2 and bullet 2 ("their first exposure to the experiment").
- A user counts once, however often shown (test 02; trap `count-exposure-rows`): bullet 1.
- Users shown both variants left out entirely (test 03; traps `both-variants-counted`, `first-variant-wins`): bullet 1, unchanged.
- Converted = a purchase at or after the first exposure, by time (tests 04, 08; traps `purchases-before-exposure`, `first-exposure-by-id`): bullet 2.
- A user who bought twice is one conversion (test 05; trap `purchase-rows-counted`): "how many of them converted" and the example.
- Percentage rounded to 1 decimal place (test 06; trap `integer-division`): `conversion_pct` row, unchanged.
- Order by `variant`, alphabetically: last line, unchanged.
- Worked example (09:00 on 2 June): unchanged.

**Old statement:**

````markdown
Fieldnote is testing a new upgrade page in the experiment `upgrade_page_annual`. Variant
`control` shows the current page and variant `annual_first` shows the yearly price first. The
product team wants the readout: in each variant, how many users bought an upgrade?

`experiment_exposures` has a row each time a user was shown an experiment; other experiments
play no part here. A purchase is an `events` row with `event_type` `upgrade_purchase`.

- A user is **in** the experiment if they have at least one `upgrade_page_annual` exposure. They
  count once, in the variant they saw. A bug showed a few users both variants: leave those users
  out entirely.
- A user **converted** if they have at least one purchase at or after their first exposure to the
  experiment, however much later. Purchases before it don't count.

For example, a user first shown `control` at 09:00 on 2 June, who bought at 08:59 that day and
again on 30 June, is one converted `control` user.

| Column | Meaning |
|---|---|
| `variant` | the variant's name |
| `users` | the number of users in the variant |
| `converted` | how many of them converted |
| `conversion_pct` | `converted` as a percentage of `users`, rounded to 1 decimal place |

One row per variant with at least one user left. Order by `variant`, alphabetically.
````

**New statement:**

````markdown
Fieldnote is testing a new upgrade page in the experiment `upgrade_page_annual`: variant
`control` shows the current page and `annual_first` shows the yearly price first. The product
team wants to know how many users in each variant bought an upgrade.

`experiment_exposures` has a row each time a user was shown an experiment; only
`upgrade_page_annual` exposures count. A purchase is an `events` row with `event_type`
`upgrade_purchase`.

- A user is **in** the variant they were shown, once however often they saw it. A bug showed a few
  users both variants: leave those users out entirely.
- A user **converted** if they have a purchase at or after their first exposure to the
  experiment.

For example, a user first shown `control` at 09:00 on 2 June, who bought at 08:59 that day and
again on 30 June, is one converted `control` user.

| Column | Meaning |
|---|---|
| `variant` | the variant's name |
| `users` | the number of users in the variant |
| `converted` | how many of them converted |
| `conversion_pct` | `converted` as a percentage of `users`, rounded to 1 decimal place |

One row per variant with at least one user left. Order by `variant`, alphabetically.
````

## 0068 Parcels that fit on the first van (easy, target 150): 221 → 194

File: `problems/0068-parcels-that-fit-on-the-first-van/problem.md`.

Still 44 over. Cut: the three-bullet layout (one paragraph now), "(exactly 150.00 kg is fine)" ("at or under" says it), "even a lighter one that would still fit" ("every parcel behind it", and the 10 kg parcel in the example).

**Tested rules kept, and where they now sit:**

- Each depot's van starts empty (test 06; trap `no-partition`): paragraph 2.
- Queue order: `queued_at`, then lowest `parcel_id` at the same moment, one parcel at a time (tests 03, 05; traps `parcel-id-order`, `range-frame-ties`): paragraph 2, unchanged.
- At or under 150 kg, exactly 150 fits (test 02; traps `strict-less-than`, `includes-overflow-parcel`): paragraph 2.
- Stop at the first parcel that doesn't fit; nothing behind it goes on (test 04; trap `skip-and-continue`): paragraph 2 and the example.
- `loaded_kg` = total once this parcel is loaded: output table, unchanged.
- Order by `depot_id`, then loading order: last line, unchanged.
- Worked example (60, 50, 45, 10 kg): unchanged.

**Old statement:**

````markdown
Every morning the first van out of each Tarnway Logistics depot is a small electric van with a
load limit of 150 kg, loaded from the front of the parcel queue at the loading bay.

Load each depot's van, starting empty, like this:

- Take parcels in queue order: earliest `queued_at` first, and lowest `parcel_id` first among
  parcels queued at the same moment.
- Keep loading while the van stays at or under 150 kg (exactly 150.00 kg is fine).
- Stop at the first parcel that would take it over 150 kg. That parcel and every one behind it
  wait for the next van, even a lighter one that would still fit.

For example, a queue of 60, 50, 45 and 10 kg loads the first two (60 then 110 kg on board). The
45 kg parcel would make 155 kg, so it and the 10 kg parcel behind it wait.

| Column | Meaning |
|---|---|
| `depot_id` | the depot |
| `parcel_id` | a parcel that goes on that depot's first van |
| `weight_kg` | its weight, as in the table |
| `loaded_kg` | the total weight on the van once this parcel is loaded |

One row per parcel that goes on a first van. Order by `depot_id`, lowest first, then in loading
order.
````

**New statement:**

````markdown
The first van out of each Tarnway Logistics depot every morning is a small electric van with a
load limit of 150 kg, loaded from the front of the depot's parcel queue.

Load each depot's van, starting empty. Take parcels in queue order: earliest `queued_at` first,
and lowest `parcel_id` first among parcels queued at the same moment. Keep loading while the van
stays at or under 150 kg. The first parcel that would take it over, and every parcel behind it,
waits for the next van.

For example, a queue of 60, 50, 45 and 10 kg loads the first two (60 then 110 kg on board). The
45 kg parcel would make 155 kg, so it and the 10 kg parcel behind it wait.

| Column | Meaning |
|---|---|
| `depot_id` | the depot |
| `parcel_id` | a parcel that goes on that depot's first van |
| `weight_kg` | its weight, as in the table |
| `loaded_kg` | the total weight on the van once this parcel is loaded |

One row per parcel that goes on a first van. Order by `depot_id`, lowest first, then in loading
order.
````

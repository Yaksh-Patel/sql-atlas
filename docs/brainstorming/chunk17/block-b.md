# Chunk 17, block B (problems 0028 to 0054): statement and hint rewrite log

Written 2026-12-11 for the chunk 18 hostile review. Only the statement body and `hints` of each
`problem.md` changed. Every other front-matter field (checked line by line) and every other file
is byte-for-byte as it was, checked by script against a copy taken before editing.
`npm run build:problems -- --check`: 107 problems, 0 errors, 0 warnings.

Word counts are body words (output table included), split on whitespace after the front matter.
Medians, before → after: **Easy** (4) 293.5 → 200.5; **Medium** (10) 295.5 → 239; **Hard** (13)
344 → 297. Every problem in this block got shorter except 0031, 0033, 0038 and 0039 (they
gained a worked example and lost little else). The ones furthest over target (0036, 0039, 0045,
0047, 0052) keep every rule a hidden test checks; the reason is in each entry.

Common changes, not repeated below:

- Every SQL fragment in a body is now words: `status = 'no_show'`, `ROUND(…, n)`,
  `PERCENTILE_CONT(0.5)`, `NTILE(4)`, `INTERVAL '7 days'`, `<=`, `::date`, `T2 <= T1 + …`,
  `h1_quartile - h2_quartile`, `100 × a / b` formulas, and every `(ORDER BY …)` after the order
  line.
- The "**Output columns**, in this order:" line is gone (the table alone, as in the 0094
  rewrite), and the order line names the columns in words. `ordered` flags all still agree.
- "NULL" in output rows is written "blank (NULL)"; "an integer" is "a whole number" or dropped
  where the value can't print differently (counts); "a `date`" is "a date (not a timestamp)".
- Hints 1 and 2 are words only (`GROUP BY`, `LEFT JOIN`, `NOT EXISTS`, `UNION ALL`, `NTILE`,
  `->>`, `regexp_replace`, `generate_series`, `::numeric`, `ARRAY[…]` and so on moved out or
  into hint 3). Hint 3 keeps only the line or two that carry the idea; where an old hint 3 was
  a near-complete recipe in prose, the prose part moved up into hint 2.
- Each problem has exactly one worked example, placed after the rule it shows.

## Per problem

**0028** Rebooked after a no-show (medium, 302 → 241). Kept: same patient and provider; not
`cancelled`, any other status counts (even `no_show`); strictly later timestamp (same-day later
slot counts, the no-show itself never); window by calendar date, day 14 included, day 15 not;
first = earliest `scheduled_at`, then lower `appointment_id`; a no-show rebooking is itself a
missed appointment; `days_later` 0 for same day; rows without a rebooking left out. Worked
example: missed 09:00 6 Jan, 15:30 on 20 Jan is in (`days_later` 14), 21 Jan out (folded into
the window bullet, tests 05/06). Dropped as redundant: "when it was booked doesn't matter" (the
tie rule says earliest `scheduled_at`; test 07 still pinned).

**0029** Last-click attribution (medium, 310 → 237). Kept: same visitor; not bot; window from
exactly 7 days (168 h) before up to the order's second, both ends included; a click after the
order never counts; latest `clicked_at`, then higher `click_id`; unattributed includes NULL
`visitor_id`; one click can credit several orders; one NULL row only when some order is
unattributed; clicked-but-uncredited campaigns don't appear (now implied by "one row per campaign
credited with at least one order"). Worked example: clicks on campaign 3 at 20:15 3 May and
campaign 2 at 11:02 4 May, order 10:30 4 May → campaign 3 (sample order 80000; shows a later
click not counting). Dropped: "`revenue` with two decimal places as stored" (numbers compare by
value).

**0030** Season leaderboard (medium, 229 → 205). Kept: season 2503 only; best = max points;
players without a 2503 run absent; position = 1 + players strictly higher (shared, skipping);
points behind = lowest strictly higher best minus own; NULL for every position-1 player; order
`position`, `player_id`. Worked example: 900, 800, 800, 700 → positions 1, 2, 2, 4 and points
behind blank, 100, 100, 100 (extended the old position example with the gap, tests 02/03).

**0031** Mutual follows (medium, 150 → 163). Kept: duplicates are one follow; self-follows don't
make a pair; lower id in `user_a`; order. Worked example: 4001↔4002 with one direction logged
twice → one row; one-way 4003→4001 → none (sample rows). Removed SQL `follower_id = followee_id`.

**0032** Organisation size per manager (hard, 378 → 294). Kept: current = `left_on` blank;
leavers keep rows and aren't in any organisation; a current employee's manager is current or
blank; blank manager heads a separate tree; no cycles; manager = current employee with a current
direct report; manager not in own organisation; levels counted from 1; order `total_reports`
desc then `employee_id`. Worked example: the sample's Dev/Felix/Yusuf/Noor chain plus Marta
(only report has left) → 2/4/3, 1/2/2, 1/1/1, Marta not a manager (tests 02/03). Shortened: the
"levels_below … 1 when all report directly" sentence (shown by Yusuf's 1/1/1).

**0033** Follow suggestions (hard, 277 → 292). Kept: duplicates one follow; self-follow rows are
not follows; C ≠ U; U doesn't already follow C; at least two distinct followees of U follow C;
direction matters; top three by count desc then lower `suggested_id`; numbered 1-3, no shared
numbers; users with none absent; order `user_id`, `suggestion_rank`. Worked example (invented,
small): U follows A, B, E; A and B follow D (count 2), only E follows F (not a suggestion); A and
B following U back doesn't make U a suggestion (tests 04/07/08). The exclusion-before-cut rule
(test 06) is carried by the definition: excluded accounts are not suggestions, so "keeps at most
three suggestions" can only pick from eligible ones.

**0034** Longest winning streak (hard, 286 → 244). Kept: season by `started_at`, `starts_at`
included, `ends_at` not; no carry-over from earlier seasons; per-player order by `started_at`
then `match_id`; any non-`win` result ends a streak (`loss`, `draw`, `left_early` named); order
not dates; longest, earliest on ties; players with no 2502 win absent; timestamps not dates;
`last_match_at` = `first_match_at` for length 1; order `streak_length` desc then `player_id`.
Worked example: win, win, draw, win, win, win → streaks 2 and 3, on one evening or over three
weeks (tests 02/03). "Other players' matches don't break it" is now "each player's own
matches" (test 07).

**0035** Products bought together (hard, 325 → 293). Kept: delivered only, others ignored
entirely; split lines are one order; quantities and prices irrelevant; A < B, distinct products;
three counts defined; total includes single-product orders; lift formula in words, rounded to 2;
top 5 by `orders_together` desc, `lift` desc, `product_a`, `product_b`; fewer → all; none →
empty; each pair once. Worked example: 9 delivered, 4/4/3 → 3 × 9 over 4 × 4 = 1.6875 → 1.69
(the sample's pair 100/101). Moved: "computed without integer truncation" to hint 2. Note: the
`lift` sort is on the output column, which is the rounded value, same as the old "rounded lift".

**0036** Daily session stats (hard, 441 → 378, over target). Kept, all tested: per user across
event types and platforms; first event starts a session; gap of exactly 30 min stays, 30 min 1 s
splits; same-user gaps only; same-moment events share a session; length in minutes with
fractional seconds; one-event length 0 and counts towards the median; session dated by its first
event, even past midnight; per-session stats; median = middle or mean of two middles, rounded to
2 only at the end; single-event share rounded to 1, two events at one moment are a two-event
session; dates with only a session tail absent; date type; order by date. Worked example: sample
users 1 and 2 on 14 May → 3 sessions (40, 0, 25 min), median 25.00, 33.3 % (across midnight,
single event, median). Long because every bullet is a separate hidden test.

**0037** Overdraft spells (hard, 318 → 297). Kept: opening balance never negative; credit adds,
debit subtracts; NULL `account_id` belongs to no account; posting order `posted_at` then
`txn_id`; every single transaction's balance counts, even in a same-moment batch; backdated late
postings; exactly 0.00 not overdrawn; spell = crossing from ≥ 0 to < 0, ends at ≥ 0;
`first_negative_at` in posting order, timestamp; lowest balance to the cent; never-overdrawn
accounts (incl. no transactions) absent via the grain line; order `account_id`. Worked example:
sample account 5001 with the backdated 1,200 + 15 credits merged into one 1,215 credit → 70.00,
-25.50, 1,189.50, -60.50, -80.50, 219.50: two spells, first at the 95.50 debit, lowest -80.50.

**0038** Accounts over screen limit (hard, 248 → 260). Kept: half-open running interval; back-to-
back plays don't overlap; same-second starts all running; 0-second plays never run; NULL
duration left out entirely; peak = most at one moment; judged by current `viewers.plan`; exactly
at the limit allowed; `first_peak_at` earliest, timestamp; order `viewer_id`. Worked example:
sample account 1 (`standard`, limit 2): plays at 20:00/110 min, 20:30/50, 21:05/45 → peak 3 at
21:05 (test 03's "overlap chain" idea shown as a true concurrency count). "Accounts with no
running plays don't appear" is implied by "over its limit".

**0039** Quickest trunk routes (hard, 351 → 357, over target). Kept: one-way links, return trips
separate rows with own hours; loops incl. back to Northgate; route = chain from Northgate never
revisiting a depot (Northgate included); legs and total hours; waiting ignored; tie-breaks hours
→ legs → ids position by position as numbers (`1 > 2 > 7` beats `1 > 10 > 7`); Northgate never a
row; nothing leaves Northgate → empty; `total_hours` as summing gives (5.5, 7.0); `route` text
format; order `depot_id`. Worked example: sample links → depot 2 via `1 > 2` (ties 2.0 h with
`1 > 3 > 2`, fewer legs) and depot 6 via `1 > 2 > 4 > 6` (5.5 h, beats direct 7.0 h). Judged
covered by schema: hours always > 0 (CHECK constraint). Long because the tie-break and output
format both need spelling out.

**0040** Provider busy blocks (hard, 320 → 299). Kept: half-open slot; `cancelled` holds no
time, every other status does; same-date appointments; merge overlaps and touches; never across
providers or days; block from earliest start to latest end, overlap counted once; date type;
whole minutes; days with only cancellations absent; order `provider_id`, `day`. Worked example:
sample provider 101 on 13 May: 08:00/120, 08:30/30, 09:15/30, 11:00/30 → 2 blocks, 150 min,
longest 120 (the long-slot-outlasts-short ones rule, tests 02/05). Dropped as redundant: "A
15-minute gap or more always separates two blocks" (any gap separates once touching is the only
join rule).

**0041** Slow searches by entry point (easy, 283 → 222). Kept: three entry points; JSON shape;
`source` always present; `latencyMs` whole ms; JSON string of digits means that number; JSON
`null` or missing key = not timed; other event types (some with `latencyMs`) don't count; slow =
1000 ms or more; `source` as plain text not `"toolbar"`; entry points with untimed-only searches
still get a row with 0s. Worked example: sample toolbar searches 420, 960, null, missing, 2750 →
5, 3, 1. The JSON code block became an inline sample. Hint 1 no longer shows `->>` (named in
words as "the double-arrow operator"); hint 2 no longer shows `'950' >= '1000'`.

**0042** Parcel weight by depot (medium, 283 → 283, over target). Kept: `origin_depot_id`; array
of objects; unweighed = missing key or JSON `null`, still a parcel; fragile only when `true`;
empty array = shipment with 0 parcels; total unrounded, 0 if none weighed; heaviest blank if none
weighed; one row per depot incl. depots with no shipments. Worked example: sample Northgate
(2.5 fragile + 9.5, 12.0, empty) → 3, 3, 24.0, 12.0, 1. Dropped: "at most two decimals" (numbers
compare by value). Length is the seven-row output table.

**0043** Every map in rotation (medium, 240 → 223). Kept: rotation = `in_rotation` true, at least
one; retired maps' and no-map matches neither help nor hurt; any mode, any result; an unplayed
rotation map blocks everyone; `rotation_matches` counts repeats, rotation maps only; players with
no matches absent (grain line). Worked example: maps 1-4 in rotation, 5 retired: 1, 2, 3, 4, 1 →
qualifies with 5; 1, 2, 5, 1 → no (sample players 3001 and 3002).

**0044** Back after two weeks (medium, 289 → 242). Kept: play day = date of `started_at`, even
past midnight; several sessions a day; ids not in time order; 14+ calendar days, whatever the
time of day; first play day never a return; return in 2024, previous day may be 2023; several
returns per player; dates as dates; order `returned_on`, `player_id`. Worked example: unchanged
(1 March → 15 March is 14, a return; 14 March is 13, not). `days_away` formula now words.

**0045** Stock-take changes (medium, 457 → 353, over target). Kept: codes equal after trimming
both ends and ignoring case, reported trimmed in capitals; several lines per item summed, even
identical lines; shelves otherwise irrelevant; blank quantity = 0 and still puts the item on the
count; `added`/`removed`/`changed` table; unchanged left out; NULL quantities for added/removed.
Worked example: three sample items: DRS-31 (40 + 15 vs 55, unchanged), TAP-81 (4 vs 4 + 5,
changed 4 → 9), ICE-70 (6 vs blank, changed 6 → 0). Dropped: "Codes have no other differences
worth cleaning" (implied by the equality rule); the "counted 0 last time and missing now is
removed / blank then 0 is unchanged" sentence (the blank-as-0 rule and the `added`/`removed`
definitions give both; test 03 pins it). Length is the two tables.

**0046** Clicks per campaign tag (easy, 304 → 184). Kept: parameters after `?`, any order; values
only letters, digits, `-`, `_`; some URLs have no `?`; `#` onwards never part of a value; only
the exact name `utm_campaign`, at most once, not `orig_utm_campaign` or `utm_campaign_id`;
lower-case; `(untagged)` exact label, only when some click has no tag. Worked example: the old
example URL → `spring-bulbs` (fragment + case). Dropped: "parameter names always lower case",
"fragment made of lower-case letters and -", "values never empty" (data guarantees no test
depends on in a way the kept rules don't cover).

**0047** Median time between funnel steps (hard, 421 → 340, over target). Kept: three step
events, others ignored; whole minutes; first event of each step only, repeats never rescue;
click to signup: T2 at or after T1, at most 7 days, exactly 7 days in, a minute more out;
signup to purchase: also T3 at or after T2 and within 7 days of T1; missing step drops out;
same minute in order, gap 0; median = middle or mean of two middles, rounded to 1; NULL when 0
visitors; always two rows; order `click_to_signup` first. Worked example: sample visitor 1004
(click 7 May 09:00, signup 9 May 18:00, purchase 15 May 08:00) → counts for click to signup with
3,420 min, not for signup to purchase (test 06's window-from-first-click rule).

**0048** Shared phone numbers (easy, 325 → 198). Kept: both cleaning steps; prefix `+44`, `0044`
or `0` then 10 digits; blanks (NULL, empty, all spaces) left out; shared = 2+ distinct
`user_id`s; repeat confirmations by one account are one account. Worked example: the four forms
of `+447700900123` (unchanged). Dropped: "UK only / app checked each number" (the cleaning rule
already says what's left), "numbers are from the film/TV ranges" (no answer depends on it).

**0049** Reshare chains (hard, 344 → 292). Kept: original = blank `reshared_from_post_id`;
reshare points to an earlier post that is in the table; no cycles; deleted hides everything
below; counts only if it and everything above (incl. original) is up; steps from 1; who reshared
doesn't matter; 0/0 for unshared originals; deleted originals absent. Worked example: invented
A-H tree mirroring the sample's 600001 (deleted G hides H) → 5 reshares, depth 3.

**0050** Working days per absence (medium, 309 → 223). Kept: both ends included, one-day
absence; every kind counted alike; every holiday date closes, whatever the region; a date listed
twice is one day; weekend holidays listed on their real date (plus substitute); working day =
Mon-Fri not in the table; 0 still gets a row. Worked example: unchanged (21-27 Dec 2023 → 3).
Judged covered by schema: `ends_on` never before `starts_on` (CHECK). "A weekend holiday takes
nothing extra off" is now implied by the working-day definition (test 06).

**0051** Card spend quartile movers (medium, 342 → 283). Kept: debits on `credit_card`
accounts, cards summed; credits and other account types ignored; H1/H2 boundaries, whole days;
nothing outside 2025; both halves required, others excluded before quartiles; sort spend desc,
`customer_id` asc; sizes differ by at most one, bigger first (`NTILE` described, not named);
quartile 1 = biggest; 10 → 3, 3, 2, 2; 3 → quartiles 1, 2, 3; `places_moved` sign; empty
allowed. Worked example: quartile 3 → 1 moves up 2 (shows the sign); the old 10/3 size examples
kept. Hint 2 no longer names `NTILE`.

**0052** Revenue retention by cohort (hard, 489 → 400, over target). Kept: pence, never 0; trial
pushes first charge later; unpaid subscriptions; new subscription, same viewer; refunds negative
and left out of everything (incl. last month of data); cohort = month of first payment over all
subscriptions; never-paid in no cohort; month k calendar months, December → January is 1; day
irrelevant (31 Jan in January); month-k revenue over any subscription; last month of data;
`cohort_month` a date, first of month; `month_0` always 100.0; percentages rounded to 1; NULL
after the data, 0.0 within it; can pass 100; order. Worked example: sample January cohort 2797
→ 1698 pence = 60.7, and the April data end making Jan's `month_3` a number but Feb's blank.
Dropped as redundant: "Payments after month 3 are not used" (only months 0-3 are reported). Long
because each data note is its own hidden test.

**0053** Nested gift bundle prices (hard, 378 → 302). Kept: `kind`; unpriced item NULL; bundle's
own price irrelevant; quantity ≥ 1; components can be bundles, shared across bundles; no cycles;
empty bundles allowed and cost 0; quantities multiply; every route counts; any unpriced item at
any depth → NULL, propagating up; to the penny; empty bundles get a row, items none. Worked
example: sample Writer's retreat (2 notecard boxes of 5 + Tea for two + 2 loose cards) = 54.05
(multiplying and the same item by two routes). Judged covered by schema: "lists each component
at most once" (primary key), "every id is in `products`" (foreign keys).

**0054** Rank within guild (easy, 249 → 203). Kept: blank XP ≠ 0; position = 1 + guildmates ranked
above (more XP; for no-XP members, everyone with XP, 0 included); ties share and skip; no-XP
members share the last position; restart per guild; `season_xp` as stored; order `guild_id`,
`guild_position`, `player_id`. Worked example: sample guild 1, 4200, 3100, 3100, 2500, blank →
1, 2, 2, 4, 5 (replaces the 900/800/800/700 example, adds the NULL case). Dropped: "a player
belongs to at most one guild" (primary key on `player_id`). Hint 2 no longer names the three
functions; hint 3 is the one `RANK() OVER (…)` line.

## For the reviewer

- **0035**: the ranking says "then by `lift`, highest first", meaning the rounded output column
  (the reference sorts by the rounded alias). Two pairs whose unrounded lifts differ but round
  equal fall through to the id tie-break. The old text said "rounded `lift`" explicitly; check
  the new wording is read the same way.
- **0033**: "exclusions happen before the top-three cut" (test 06) is no longer a separate
  sentence; it follows from "keeps at most three suggestions" where a suggestion is already
  defined to exclude followed accounts. Check that reads unambiguously.
- **0040**: dropped "A 15-minute gap or more always separates two blocks"; nothing in the rules
  merges slots with any gap, so it was redundant, but the old wording hinted the data sits on a
  15-minute grid.
- **0038**: "Judge each account by its current plan" has no test that could fail it (there is no
  plan history table); kept as harmless context.
- **0036, 0039, 0045, 0047, 0052** are 60-120 words over target. I found no rule there that is
  untested, so I left them long rather than drop one.
- **Process note**: the session scratchpad was shared with the block A writer. My first helper
  files went to its root (`apply.py`, `dump.sh`, `verify.mjs`, `orig/`) before I noticed and
  moved to `blockb/`. If block A's helpers had the same names, mine may have overwritten them.
  Nothing in the repo was affected.

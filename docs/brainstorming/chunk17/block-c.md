# Chunk 17, block C (problems 0055 to 0081): statement and hint rewrite log

Written 2026-12-11 for the chunk 18 hostile review. Only the statement body and `hints` of each
`problem.md` changed; every other front-matter field and every other file is byte-for-byte as it
was (checked by script against a copy taken before editing). `npm run build:problems -- --check`:
107 problems, 0 errors, 0 warnings (one earlier run failed on 0037's timing gate, outside this
block; the next run passed).

Word counts are body words (output table included), measured with `wc -w`-style splitting on the
text after the front matter. Medians, before → after: Easy (7) 262 → 196; Medium (12) 322 →
257.5; Hard (8) 331 → 295.5. Every problem got shorter or stayed level (0060), but the Mediums in
this block test 6 to 10 rules each and stay above the 200 target rather than drop one.

Common changes, not repeated below: every SQL fragment in a body (`ORDER BY …`, `ROUND(…, 1)`,
`>= '2025-10-01'`, `upper(trim(…))`, `100 × a ÷ b` formulas, `account_status = 'active'`) is now
words; the "**Output columns**, in this order:" line is gone; the order line names the columns in
words ("Order by `spend`, highest first, then by `merchant_category` alphabetically") and agrees
with `ordered`; "(an integer)" / "(text, lower case)" notes were dropped where the value can only
print one way, and kept as "as a date, not a timestamp" / "as a timestamp without time zone" /
"as an interval" where it can print differently; NULLs are "blank (NULL)". Window edges are "from
00:00 on X up to, but not including, 00:00 on Y", as in block A. Hints 1 and 2 are words only
(names in backticks allowed): function and clause names (`LAG`, `LEFT JOIN`, `EXISTS`, `GROUPING`,
`jsonb_each_text`, `EXCEPT ALL`, `IS NULL`, `HAVING`, `OVER ()`) were reworded; hint 3 keeps only
the line or two that carry the idea. Worked examples use invented numbers unless noted.

## Per problem

**0055** Members by posting activity (easy, 208 → 185). Kept: member = `active` and joined before
00:00 1 Nov (test 06); October window edges (test 03); replies count, deleted posts never count
(test 05); groups 0 / 1–2 / 3+ (test 04); a group with no members gets no row (test 02). Worked
example: three October posts, one deleted → `light`; joined 22:00 on 31 October, no posts →
`none` (tests 05/06). The bucket table became one sentence. Hint 2 no longer says `LEFT JOIN` /
`ON` / `WHERE`.

**0056** Time since previous scan (easy, 278 → 196). Kept: same parcel's latest earlier scan;
`scan_id` is not in time order (one-line data note, test 03); tie on `scanned_at` → smaller id
earlier, other gets `00:00:00` (test 05); first scan NULL, not zero (test 04); interval printed in
days + hh:mm:ss, never months, not seconds (test 06, now in the output row). Worked example: 09:00
1 June → 11:15 3 June = `2 days 02:15:00`. The paragraph on how Postgres prints intervals folded
into the `since_previous` row.

**0057** Unique newsletter subscribers (medium, 329 → 214). Kept: exactly three cleaning rules
(trim ends, lower-case, drop from first `+` to `@`); dots and domain stay (tests 03/07); data
guarantee of one `@` and no `+` after it; NULL/empty/all-space emails belong to nobody (test 05);
first signup by `signed_up_at` then lower `signup_id` (test 06); one source per subscriber (test
04); source with no first signups gets no row. Worked example: `Joe+win@mail.example ` at 10:00
(quiz) and `joe@mail.example` at 09:00 (footer) → one subscriber credited to `footer`;
`j.oe@…` and `joe+x@other.example` are two more. Dropped the separate `ana+promo+june` example;
"first `+`" in the rule covers the second-plus case. `regexp_replace`/`split_part` names left
hint 1.

**0058** Win-back offer eligibility (medium, 314 → 238). Kept all five rules: window 00:00 2 Jan
up to 00:00 3 Apr 2026, never-ordered not lapsed (test 02); unsubscribed at or after 00:00 1 July
still eligible, NULL eligible (test 06); opt-in must be `true`, NULL = never asked (test 05);
GB/IE or VIP anywhere (test 04); any suppression row out, NULL-customer rows suppress nobody
(test 03); order by `customer_id` (test 07). Worked example: VIP in `DE`, last order 16:45 on
2 April, unsubscribed 3 July → eligible unless suppressed; same without VIP → not. Hint 2's
`BETWEEN` and `NOT IN` became words.

**0059** Drivers with a perfect month (medium, 253 → 229). Kept: June by `promised_date` whatever
the delivery date (test 04); on time = handed over any time on or before the promised date
(test 03); still out counts as late (test 02); at least 5 (test 05); none late (test 06); empty
result allowed (test 07); order by `deliveries` desc then `driver_id`. Worked example: five June
shipments, the last at 23:59 on 30 June → perfect with 5; at 00:00 on 1 July or still out → not
(tests 02/03/04). Hint 1 no longer says `HAVING`/`WHERE`.

**0060** PC and console, not mobile (medium, 196 → 196). Kept: season window 00:00 1 July up to
00:00 1 Oct 2025 (test 05); season by start time even if it ends later (test 05); other seasons
count neither way (test 04); guests belong to no player (test 03); each player once (test 06).
Worked example: PC on 30 Sept at 23:00 + console in August + mobile last June → qualifies; add a
July mobile session → not. Hint 2's `INTERSECT`/`EXCEPT` precedence is now "'in both' binds more
tightly than 'minus'".

**0061** Kill feed from match log (hard, 469 → 384). Kept: the whole-line kill shape with its
optional weapon (one or more lower-case words) and optional assist, weapon first (test 02); one
example kill line kept as a `text` block; system, chat and cut-off lines ignored (tests 03/04);
handles letters/digits/underscores, case-insensitive, reported lower case (test 06); fall = death
and no kill, never an assist (test 05); everyone named in a kill line gets a row (test 08);
position by kills then assists with skipping ties (test 07); no rows for a match with no kill
lines (test 04); order by match, position, handle. Worked example: three invented lines (`Ana`,
`Bex`, `Cyd`) give 1/0/0 and 1/0/1 sharing position 1, 0/1/2 at position 3, with a case-mixed fall
(tests 05/06/07). Dropped: "handles are 3 to 16 characters" (no test or solution depends on the
length; the reference pattern is `\w+`). Over the Hard target; every remaining sentence is a
parsing rule a hidden test checks.

**0062** Healthy moderation record (hard, 333 → 317). Kept: quarter window (test 08); cut-off
00:00 2 Oct; within 24 hours inclusive, open reports never quick (tests 03/05); wait to resolved
or to the cut-off (test 04); at least 5 (test 07); at least 90% by the exact share (test 02);
no wait over 72 hours, exactly 72 fine (tests 04/06); order by the rounded percentage desc then
`community_id` (test 07). Worked example: 10 reports, 9 quick, one open since 06:00 29 Sept (66 h)
→ healthy at 90.0; made at 23:00 28 Sept (73 h) → not. "10 of 11 is 90.9" moved into the output
row. `bool_and`/`MAX` names left hint 2; hint 2 also gained the integer-division nudge.

**0063** Reconcile lab result exports (hard, 488 → 332). Kept: result = five columns, `line_no`
never compared; code and unit trimmed and upper-cased (tests 05/06); value compares as a number
(5.40 = 5.4, test 09); NULL matches NULL in the same column only (tests 03/04); repeats count copy
for copy (test 02); both directions (test 07); one row per missing copy, empty when reconciled
(test 08). Worked example: 3 lab lines vs 1 record line → 2 identical rows with `missing_from`
`record` (test 02's shape). Hint 2's `EXCEPT`/`EXCEPT ALL` and `unit = unit` became words.

**0064** Top reaction per community (hard, 280 → 246). JSON facts kept in words (rule 9): keys
vary, `{}` for no reactions, string tallies like `"8"` count as numbers (test 03), JSON `null`
adds nothing (test 04), total is a whole number. Kept: sum not count (test 05); ties all kept
(test 02); only totals above 0 can be top, else no rows (test 06); per community (test 07);
order by `community_id` then `reaction`. Worked example: `{"like": 4, "helpful": 9}`,
`{"helpful": "3", "like": 8}`, `{"wow": null}` → `helpful` and `like` tied on 12; `wow` no total.
`jsonb_each_text` named only in hint 3 now.

**0065** Ward occupancy at shift change (hard, 329 → 260). Kept: handovers 07:00/15:00/23:00 on
every day from `first_day` to `last_day` inclusive (tests 06/07/08); on the ward = admitted at or
before and discharged after or not yet (tests 02/03); moves create a new stay starting when the
old one ends (test 05); every ward × shift change incl. 0 (test 04); `shift_at` is a timestamp
without time zone; local times. The inline pseudo-formula block (`admitted_at <= t and …`) became
a sentence. Worked example: at 15:00, admitted at 15:00 counts, discharged at 15:00 doesn't, moved
Larch → Rowan at 15:00 counts once on Rowan (ward names from the sample, invented situation).

**0066** Cast list in billing order (easy, 238 → 200). Kept: drama, years 2021–2023 both included
(test 04); billing order, positions can skip (test 03); remakes share names, each `title_id` its
own (test 05); comma-and-space separator; NULL with no credits (test 02); order by `title_id`.
Worked example: invented names at positions 5, 1, 2 → `Joel Tan, Ines Varga, Rhea Moss` (the old
statement's names were the sample's). "Credited at most once per title" dropped (schema `UNIQUE`).

**0067** Card spend share by category (easy, 262 → 202). Kept: card purchase = `debit` with a
category; refunds neither add nor subtract (test 02); uncategorised rows not card spend; October
window (test 03); round only the share, shares need not sum to 100; order by `spend` desc then
category (test 06). Worked example: 120.00 of 480.00 → 25.0.

**0068** Parcels on the first van (easy, 268 → 221). Kept: queue order by `queued_at`, ties by
lower `parcel_id` (test 03); at or under 150 kg, exactly 150.00 fits (test 02); stop at the first
parcel that doesn't fit, nobody jumps the queue (test 04); each depot's van starts empty (test
06); order by depot then loading order (test 05). Worked example: 60, 50, 45, 10 kg → first two
load (60, 110); 45 would make 155 so it and the 10 wait. Dropped the data note "weight more than
0, at most two decimals" (schema `CHECK` and type show it).

**0069** Runner-up daily active count (easy, 186 → 154). Kept: NULL days left out (test 06);
second-highest distinct count (test 02); exactly one row, NULL when there is no runner-up (tests
03/04/05/07). Worked example: 820, 820, 760, 700 → 760 (the old one used the sample's 5812/5640).

**0070** Every clinic, every visit type (easy, 269 → 174). Kept: completed only; March window
(test 02); every clinic × every active type, withdrawn types out even with March visits (test 04);
0 for empty cells (tests 03/05); grid size line (3 × 4 = 12). Worked example: a dental check-up
that was a no-show and a physio visit completed on 27 February both show 0 (sample's shape,
invented wording). The `visit_types` description was cut to the `is_active` rule in the task.

**0071** Missing cheque number ranges (medium, 315 → 243). Kept: numbers per account (test 05);
repeats are not gaps (test 02); unreadable NULL numbers ignored (test 04); only between lowest and
highest; runs of consecutive missing numbers, first = last for one (test 03); no rows for no gaps
(test 06); order by account then `first_missing` (test 07). Worked example: 41, 42, 44, 45, 45, 49
→ 43 (one) and 46–48 (three), with a repeat in it (old example was 201…209).

**0072** Headcount by level with subtotals (medium, 414 → 278). Kept: current = `left_on` blank
(test 03); departments by id, names can repeat (test 04); unplaced hires in `Unassigned` with its
own level and subtotal rows and blank `department_id` (tests 02/07); three kinds of row incl. the
grand total (test 05); no zero rows, no block for a department with no current staff (test 03);
block order and level order with the `All levels` row last in its block (test 06). Worked
example: invented department 15 Support, L1 2 and L4 1 → `L1` 2, `L4` 1, `All levels` 3 (the old
one quoted the sample's Engineering block). Hints 1 and 2 no longer name `ROLLUP`/`GROUPING`.

**0073** Orders beside first and latest (medium, 339 → 281). Kept: delivered only, for both the
rows and first/latest (test 03); half-year window (test 04); first/latest over all delivered
orders whenever placed (test 04); time order by `ordered_at`, ties by lower `order_id` (test 02),
ids otherwise not in time order (test 06); `change_from_first` = amount minus first, 0 for the
first order (test 05). Worked example: delivered 40.00 Nov 2024, 25.00 Feb 2025, 70.00 Sep 2025
plus a cancelled Dec 2024 order → one row: 25.00, 40.00, 70.00, -15.00. "Amounts are exact, no
rounding" dropped (nothing to round). `FIRST_VALUE`/`LAST_VALUE` names left hint 2.

**0074** DM reply rate without bans (medium, 359 → 278). Kept: banned for a message when
`banned_at` at or before `sent_at` (test 03); backdated bans (test 03); both sender and recipient
checked (test 02); bans after the message don't matter (test 04); week window (test 05);
replied = any message names it, whenever and by whoever (test 06); 1 decimal place (test 07);
days with no counted message left out (test 08); order by `sent_on`. Worked example: a question
and its two replies on one day → 3 messages, 33.3; a message to an account banned an hour
earlier doesn't count. "Only the recipient can reply" dropped (no rule depends on it).

**0075** First-round pairings by seed (medium, 366 → 286). Kept: remaining = no `withdrawn_at`;
seeds not renumbered (test 02); pair by position, not seed number (tests 02/04); bye row with the
highest match number and blank opponent (test 03); each cup on its own, match numbers from 1
(test 05); no rows for an empty cup (test 06); order by cup then match. Worked example: remaining
seeds 1, 3, 4, 6, 9 → 1 v 3, 4 v 6, bye for 9 (old: 1, 2, 4, 5, 7).

**0076** Over budget three days running (medium, 315 → 288). Kept: daily spend = sum of the day's
charges by UTC calendar date, 00:00:00 belongs to the new day (tests 02/06); strictly over the cap
(test 04); no cap never over; runs of consecutive dates, a no-charge date breaks a run (test 03);
3 or more (test 05); each run whole, several per campaign (test 07); overspend sum; empty result
allowed; order by campaign then `first_day`. Worked example: cap 100.00, spends 120.00 (two
charges), 130.00, 105.00 on 1–3 June, exactly 100.00 on 4 June → one run, overspend 55.00
(covers tests 02/04).

**0077** Features that grew every month (medium, 306 → 232). Kept: Jan–June window (test 06);
calendar month of `used_at`; distinct users (test 04); empty month = 0 (test 02); strictly more
each month (test 03); January not compared, can be 0 (test 05); per feature (test 07); order by
`june_users` desc then `feature`. Worked example: 0, 2, 3, 5, 6, 9 → grew, 9; 4, 5, 0, 6, 7, 8 → no;
1, 2, 2, 3, 4, 5 → no. The window was "up to and including the last second of 30 June"; it is now
the block A wording (same on whole-second data).

**0078** Median from a watch-time histogram (hard, 312 → 258). Kept: buckets can be 0 and a genre
can be all zeros → total 0, blank median (test 05); odd n → middle play (test 03), even n →
average of the two middle plays, can end in .5 (test 02); not rounded; one row per genre. Worked
example: 3 @ 10, 0 @ 20, 2 @ 30, 1 @ 50 → n = 6, places 3 and 4 → 10 and 30 → 20 (shows an empty
bucket at the middle, test 04); "30 and 45 give 37.5" replaces the sample's 22 and 47.

**0079** Applicant records to merge (hard, 354 → 315). Kept: match on trimmed, lower-cased email
(test 02); NULL/empty/all-space email matches nothing (test 03); names and phones don't matter;
filled fields with empty and all-space values not filled (test 04); survivor = most filled, then
earliest `created_at`, then lowest id (tests 05/06/08); one row per removed record, empty when
nothing merges (test 07); order by `removed_id`. Worked example: records 4 (1 filled; all-spaces
CV), 7 and 9 (2 filled each, same moment) → 7 kept, 4 and 9 merge into it.

**0080** Tiered volume discount (hard, 327 → 276). Kept: per-band (tax-bracket) discount; both
edges included (test 02); blank `to_unit` = open (test 03); no overlap, gaps and a start above 1
allowed (tests 04/06); empty tier table (test 07); round once per line, halves away from zero
(test 08); net from the rounded discount; one row per line incl. no discount. Worked example:
4% on 20–59 and 10% from 60, 80 units at 2.50 → 200.00, 9.25 (4.00 + 5.25), 190.75 (old example
used the sample's tiers and its 120-unit line). `LEAST` named only in hint 3.

**0081** Card spend year on year (medium, 344 → 272). Kept: card purchase definition and refunds
ignored (test 05); calendar month by UTC `posted_at`, month edges (test 04); compare with the
same month of 2024 only, never 2023 (test 03); 0 for last year when empty, growth blank (test 03);
rows only for 2025 months with purchases (test 07); `month` a date, not a timestamp; growth over
last year's spend, rounded to 1 place, negative for falls (test 06); order by `month`. Worked
example: 250.00 vs 200.00 → 25.0; 300.00 vs nothing → 0 and blank. Hint 1's `date_trunc` and hint
2's `LAG(spend, 12)`/`LEFT JOIN` became words.

## For the reviewer

- **Explanations quote the old worked examples.** 0071's explanation says "from 205 to 209 is a
  step of 4" (the old statement's 201…209 example; the new example uses 41…49), and 0080's says
  "a 120-unit line would get 15% off all 120 units" (the old example's tiers; still true of the
  sample data, but no longer in the statement). Both still read correctly on their own; left
  untouched as the brief says.
- **0069 has no row-order sentence.** It returns exactly one row (`ordered: false`), so the
  statement says "Exactly one row, always" instead, as block A did for 0019.
- **0061 is 384 words against a Hard target of about 280.** The kill-line grammar, the three
  kinds of ignored line, case-insensitive handles, falls and the ranking rule are each checked by
  a hidden test. I dropped only the unenforced "3 to 16 characters" handle length.
- **Medium median is 257.5 words** (target about 200). 0072, 0073, 0074, 0075 and 0076 are each
  between 278 and 288; each tests 7 to 10 separate rules and I kept every one.
- **0081 alts filter `spend > 0`** (`calendar-then-lag-12`, `pivot-by-month-number`) to decide
  which 2025 months get a row, while the reference keeps any month with a purchase row. They agree
  only because purchase amounts are positive; a 0.00 card purchase would split them. No test has
  one, and the schema doesn't forbid it.
- **0065's worked example reuses the sample's ward names** (Larch, Rowan) in an invented
  situation; harmless, mentioned for completeness. Every other example in this block uses
  invented values.

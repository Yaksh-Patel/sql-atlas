# Chunk 17, block D (problems 0082 to 0107): statement and hint rewrite log

Written 2026-12-11 for the chunk 18 hostile review. Only the statement body and `hints` of each
`problem.md` changed; every other front-matter field and every other file is byte-for-byte as it
was (checked by script against a copy taken before editing). `npm run build:problems -- --check`:
107 problems, 0 errors, 0 warnings.

Word counts are body words (output table included), measured with `wc -w` on the text after the
front matter, as in block A (so table pipes count as words). Medians, before → after: Easy (11)
277 → 215; Medium (6) 308 → 266.5; Hard (9) 424 → 350. Every statement got shorter. This block
held the longest statements on the site (0107 was 659, 0084 543, 0086 478), and these problems
test many rules each, so all three medians are still over target; no tested rule was dropped to
get under it.

Common changes, not repeated below: every SQL fragment in a body (`ORDER BY …`, `ROUND(…, 1)`,
`INTERVAL`, `<=`, `::date`, `×` and `÷` formulas, `status = 'completed'`) is now words; the
"**Output columns**, in this order:" line is gone; the order line names the columns in words
and agrees with `ordered`; types are in words ("as a date, not a timestamp", "as text"); NULL
outputs are "blank (NULL)". Window edges are written "from 00:00 on X up to, but not including,
00:00 on Y". Hints 1 and 2 are words only (`LEFT JOIN`, `WHERE`, `GROUP BY`, `HAVING`,
`COUNT(DISTINCT …)`, `LAG`, `CASE`, `lpad`, `jsonb_each_text`, `LATERAL`, `<`, `<=` moved out or
into hint 3); hint 3 keeps the line or two that carry the idea, without backticks. Worked examples
use invented numbers wherever the old one copied a sample row (noted per problem).

## Per problem

**0082** New subscriptions vs same days last year (hard, 424 → 354). Kept: cut-off = calendar
date of latest `started_at`, never today; count subscriptions, not viewers; this year = 1 Jan to
end of cut-off day; last year = 1 Jan to end of the same month/day, or 28 Feb for a 29 Feb
cut-off (test 06); one row per plan incl. empty (test 04); growth -100.0 and NULL cases (test
04); rounding to 1 place (test 05, "3 to 4 is 33.3" in the table). Windows now in the half-open
house form (tests 02, 09). Worked example: the old leap-year pair (28 Feb 2025 leaves 29 Feb 2024
out; 1 Mar 2025 takes it in), tests 07/08. Order: `screen_limit` from `plans`, fewest first, then
`plan`, with "not an output column" kept. The "why compare like for like" sentence trimmed.

**0083** New and returning buyers (easy, 269 → 224). Kept: buyer = at least one order in the
calendar month, once per month; new = month of first-ever order over all history (test 02);
returning = any later month; a new buyer ordering twice in that month is not also returning
(test 03); 2025 window as half-open (test 04); no row for an empty month (test 05); zeros shown.
Worked example (invented): first order Nov 2024 + two in Jan 2025 → one returning; first two
orders both in Jan 2025 → one new, not returning. `DISTINCT` removed from hint 2.

**0084** Retention triangle (hard, 543 → 391). Kept: session's month = month of `started_at`
(test 03, the past-midnight bullet folded into this); linked guest sessions before `joined_at`
are not activity, a session exactly at `joined_at` counts ("at or after", test 04); every player
in their cohort incl. never-played (test 06); month k = calendar month k after, days don't matter
(31 Jan → 1 Feb is month 1); cut-off date over all sessions incl. guests; observable = last day
on or before cut-off date (tests 07/08); 0 when observable and nobody played (test 05); NULL when
not observable; one row per join month. Worked example: Nov 2024 cohort, month 2 is Jan 2025
(test 02's year crossing) and is observable with a latest session at 08:00 on 31 Jan, not with
23:59 on 30 Jan (test 08's rule; times reworded from the old March example). Dropped as not
answer-changing: "`session_id` values are not in time order", "never use today's date" (the
cut-off is defined from the data).

**0085** Onboarding checklist (easy, 293 → 215). Kept: one row per step in `onboarding_steps`
incl. 0s (tests 03, 05); completed = at least one `completed` event whatever else, regardless of
earlier steps; count members once (test 02); dismissals don't count (test 06); retired step ids
left out (test 04); order by `step_no` (test 07). Worked example (invented): dismissed step 2,
then completed twice → counts once; only dismissed → doesn't. "Always lower case" dropped (the
sample shows the values).

**0086** Referral to first session (hard, 478 → 383). Kept: each referral counted on its own
(test 02); appointments by `referral_id`, none = ignored; only `completed`, only the two visit
types (test 03); calendar days; step 2 window from referral day to +14, both included (test 04),
earlier dates never count (test 05); assessment = earliest in-time one, no restart (test 06); step
3 strictly after the assessment's time and at most 28 days after its date (tests 04, 08); late
assessment never reaches step 3 (test 07); a session before the assessment doesn't block a later
one; referral month = month of `referred_on`; percentage rounded to 1 place. Worked example: the
old 3 March / 10 March timeline, kept because it shows both windows and the same-day rule at
once (these dates are not in the sample). "`cancelled`, `no_show`, `scheduled` never count" now
covered by "only `completed`".

**0087** Mandatory training (easy, 240 → 200). Kept: current = no `left_on` (test 04); mandatory
flag (test 05); any completion counts, however old; contractors' NULL `employee_id` rows settle
nothing (test 02); each pair judged on its own (test 03); empty result possible (test 07).
Worked example (invented codes): `HS-200` done twice plus an optional course, `DP-200` not → owes
only `DP-200`. The `NOT IN`/NULL warning is in hint 2 in words (it named `NOT IN`, `NOT EXISTS`
before).

**0088** Survey answer rates (medium, 366 → 270). JSON rule 9 facts kept in words: missing key =
not shown (test 04); JSON `null`, `""` and all-space strings = skipped (tests 02, 03); numbers,
strings and both booleans are answers (`false` counts); `{}` possible; `question` as text; rate
rounded to 1 place (test 06, "2 of 3 is 66.7"); a question nobody answered still has a row with 0
(test 05). The JSON example object stays (it is data, not SQL). Worked example: that object shows
four questions and answers two (`comments` "" and `heard_from` null are skips). "Lower snake
case" and the version history detail dropped. Hint 1 no longer names `jsonb_each_text` or
`LATERAL` (described in words); hint 3 has them.

**0089** Bin location codes (medium, 433 → 295). Kept: only warehouses have no parent; level
order with skips (tests 02, 03); empty nodes (test 06); orphaned = parent chain hits a missing
node (test 04); pieces and prefixes; aisles and bins two digits, others no leading zero (test
05); skipped level adds no piece; warehouse first (test 07); only bins, only non-orphaned. The
five-row piece table became one sentence. Worked example: `WH3-A11-B02` (from the old statement,
not the sample). "Aisles and bins are numbered 1 to 99" dropped: "written as two digits" covers
the data.

**0090** Page load median and p90 (easy, 367 → 249). Kept: NULL = timeout, counted on its own
and left out of the percentiles (test 03); interpolated percentile at position 1 plus p times
(n minus 1) (test 02); rounded to 1 place; all-timeout release has a row with 0 and blank
percentiles (test 04); one row per release with a load. Worked example (invented): six loads
500–2,000 → 750.0 and 1450.0 (replaces "position 4.6" prose and the sample-shaped numbers).
"Not 0 ms, and not 20,000 ms" dropped (define, don't warn); "left out entirely" covers it.

**0091** Contacts across email and post (easy, 285 → 219). Kept: non-bounced emails and every
letter; each counted on its own incl. same-day repeats (test 02); `recipient_id` is a customer
id; contact day = date of `sent_at` / `posted_on`; quarter half-open (test 04); last contact as a
date (the timestamp-stacking trap); one row per customer with a contact, either channel (test 03);
bounced-only customers have no row (test 05, follows from "contact"). Worked example (invented
time): email at 20:15 on 30 Sep + two letters that day → 3 contacts, last 2025-09-30.

**0092** Conversations from direct messages (medium, 319 → 267). Kept: unordered pair, smaller id
as `user_a` (test 07); both directions in one timeline (test 03); less than 60 minutes joins, 60
or more starts a new one (test 02); only gaps within the pair (test 04); one row per conversation,
`ended_at` = `started_at` for one message (test 06); order by `user_a`, `user_b`, `started_at`.
Worked example (invented times): gaps of 20:30 and 59:59 stay, exactly 60:00 starts a new one.
"Same moment = same conversation" and "can run past midnight" dropped as they follow from "less
than 60 minutes" (tests 05, 06 still pass under the definition).

**0093** Leave days, overlaps once (hard, 377 → 323). Kept: both dates included; every `kind`
counts; a day covered twice is one day (test 02); spell = consecutive days, overlaps and
back-to-back merge (test 03), any gap day splits, weekend or not; only 2025 days, clipped at both
ends (test 04); one row per employee with a 2025 day; order by `leave_days` desc, `employee_id`
(test 07). Worked example (invented, replaces the sample's 3–11 March): 2–6, 4–10, 11–12 June →
one 11-day spell; 16 June starts a second. The "not 12" warning dropped.

**0094** Click-through rate (easy, 277 → 194). The approved rewrite from `statement-style.md`,
word for word, except the worked example: the approved "275 clicks over 15,500 impressions is
1.77" is sample campaign 1's answer, so it is now two invented days (100/5,000 and 10/100 → 110
over 5,100 = 2.16), which also shows the weighting rule (tests 02, 05). Hints are the approved
three.

**0095** Conversion by variant (easy, 375 → 221). Kept: only `upgrade_page_annual`; a user counts
once in their variant (test 02); users in both variants left out entirely (test 03); converted =
a purchase at or after the first exposure, however much later, earlier ones don't count (test
04, "at or after" covers the same second); a repeat buyer converts once (test 05); rounding to 1
place (test 06); one row per variant with users; order by `variant`. Worked example (invented): a
purchase one minute before the first exposure plus one weeks later → converted once.

**0096** Members who went quiet (easy, 256 → 206). Kept: leave out `deactivated` (test 05);
replies count; October and November 2025 as half-open windows (test 02); other years don't
qualify or rule out (test 03); coming back in December doesn't matter (test 04); order by
`october_posts` desc, `user_id`. Worked example (invented time): posted late on 31 Oct 2025, in
Nov 2024 and Dec 2025 → quiet, 1 October post. Hint 2's `ON`/`WHERE` and the range SQL now in
words.

**0097** Season standing by region (easy, 328 → 242). Kept: season 2503 only; within region;
`share_below` over the other players, ties not below, alone = 0 (test 02); `share_at_or_below`
over everyone, ties included (tests 03, 04); fractions 0 to 1, not rounded; one row per rated
player. Worked example (invented, replaces the sample's eu field): 1000, 1200, 1200, 1500 → 1 in
3 and 3 in 4. The region value list dropped (shown in the sample).

**0098** Shipments still open (easy, 265 → 214). Kept: NULL status = no scan yet = open (test
02); March 2025 half-open, other years out (tests 03, 04); open unless `delivered`; output
columns as stored; order by `picked_up_at` then `shipment_id` (test 06). Worked example: 22:50 on
31 March with no scan → listed; 00:00 on 1 April → not (the sample's 19:35 replaced). The status
value list and the "ids follow booking order" sentence dropped (sample shows both; the order
line pins the answer).

**0099** Orders by value band (easy, 233 → 189). Kept: nine £25 bands with an open `200+`; lower
edge in, upper edge out (tests 02, 03); every order counts; every band appears with 0 (tests 05,
06); text labels; lowest band first. Worked example: 24.99 → `0-25`, 25.00 → `25-50`, 200.00 and
480.00 → `200+` (480.00 invented, test 04's open band). "Not alphabetical" warning dropped; the
order sentence says lowest to highest.

**0100** Double-booked clinicians (medium, 295 → 266). Kept: half-open slots; clash = same
clinician and shared time, inside and identical included (test 05); back to back not a clash
(test 02); cancelled hold no time, every other status does (test 03); higher id can start
earlier (test 04); each pair once, smaller id first; overlap in whole minutes; no rows if none
(test 07); order by the three ids. Worked example (invented): 812 at 10:40 for 30 and 815 at
10:20 for 45 → 25 minutes (also shows the higher id starting first).

**0101** Order totals at the price in force (medium, 297 → 226). Kept: periods from `valid_from`
included to `valid_to` excluded (test 02); NULL `valid_to` = current, no end (test 03); changes
at any time of day (test 02's 14:00); sales and back (test 05); every line in exactly one period
(tests 04, 06 rely on it); line = quantity times price; exact, no rounding; one row per order.
Worked example (invented): change at 14:00 on 3 June, three units at 14:00 → new price, at 13:59
→ old. "A product appears at most once in an order" dropped (the primary key says so).

**0102** Review scores wide to long (medium, 250 → 211). Kept: NULL = not reviewed, row can be all
NULL; best = highest score, ties to the earliest year then quarter (tests 03, 04);
`quarters_reviewed` over all years; never-reviewed people have no row (test 05). Worked example
(invented): 4 in Q4 2023, 5 in Q2 2024 and 5 in Q1 2025 → Q2 2024, 5, 3 reviewed. "Not a score
of 0" warning dropped.

**0103** Loan repayment schedule (hard, 425 → 331). Kept: balance starts at principal; monthly
interest is a twelfth of `annual_rate` percent, rounded to the penny, halves up, and the rounded
figure is added (test 02); payment is the instalment unless balance plus interest is no more than
it, then everything and the schedule ends at 0.00 (tests 03, 04, 05, 07); due n months after
`issued_on`, counted from it, last day of a shorter month (test 06); `due_on` a date. Worked
example (invented, the old £900 one was sample loan 303): £500 at 6% paying £300 → £2.50, £202.50,
£1.01, last payment £203.51. The "÷ 1200" formula is now words. Hint 3 no longer carries the due
date (moved to hint 2 in words).

**0104** FIFO cost of each dispatch (hard, 416 → 350). Kept: per item; lots by `received_at`,
then lowest `lot_id` (test 05); dispatches by `dispatched_at`, then lowest `dispatch_id`; ids not
in time order (test 04); as many lots as needed (test 02); stock never runs out; `lots_used`
counts lots with at least one unit (test 03, edge-touching lots give nothing); exact cost; items
never dispatched have no rows (test 07). Worked example (invented, the old one was sample dispatch
906): a 75-box dispatch over four lots → £239.00 from 4 lots. Hint 2's interval inequality is now
words.

**0105** Linear attribution (hard, 404 → 304). Kept: same visitor; at or before the order,
including the same second (test 02); no more than 30 days (720 hours) before, both ends included
(test 03); a touch is not used up (test 04); equal shares, two touches in one channel are two
shares (test 07); unattributed incl. NULL `visitor_id` go whole into one blank-channel row (test
06); round the channel totals, not each share (test 05: "exact shares, rounded … only at the
end"). Worked example (invented, the old £45 one was sample order 80002): £80 with four touches →
search 0.5 / £40.00, email and video 0.25 / £20.00. The "credits add up to the number of orders"
check sentence dropped (it is in the explanation).

**0106** Accounts linked through devices (hard, 318 → 234). Kept: two different accounts on one
`device_id`, login time irrelevant; links carry over any number of steps, both directions (tests
02, 03, 05); group named by smallest `player_id`; accounts sharing nothing have no row (tests 04,
08); the naming account has a row too. Worked example (invented ids, the old one was sample
3002/3008/3012): 4100 and 4200 linked only through 4300 → group 4100 (test 05's shape).

**0107** MRR movements (hard, 659 → 427). Kept: per viewer across subscriptions (test 05); refunds
out entirely, incl. for the last month (test 06); MRR = last charge in the calendar month, 0 if
none (tests 05, 07); compare with the calendar month before, Dec → Jan consecutive (test 04); the
five-movement table, with reactivated now "not the viewer's first month with a charge" (test 02);
report every month from first to last charge month incl. quiet ones (test 02); whole pence, 0 not
NULL. Worked example: the old invented 1099/599 viewer (not in the sample). Dropped as following
from the definitions: trial timing and trial cancellations (new = first month with a charge, test
06), renewal day-of-month, "back within the month never left" (test 07), "churn in the last
month isn't reported" (test 03), and the closing identity at the end (it is in the context
sentence).

## For the reviewer

- **All three medians are still over the length targets** (Easy 215 vs ~150, Medium 266.5 vs
  ~200, Hard 350 vs ~280, counted with table pipes as block A did; roughly 25 fewer without
  them). Every problem here tests 6–10 rules, and I kept each one. The longest are 0107 (427, the
  five-movement table carries most of it), 0084 (391) and 0086 (383).
- **0094's worked example differs from the approved rewrite.** The approved "275 over 15,500 is
  1.77" is sample campaign 1's answer row; I swapped in invented numbers (110 over 5,100 is
  2.16) that also show why days are pooled. Everything else is the approved text. Revert if the
  approved wording should stand exactly.
- **0097 asks for unrounded fractions.** `alt/self-join-counts.sql` returns `numeric` (1/3 to 20
  digits) where the reference returns `float8`, and both pass, so the grader must allow a small
  difference. If it doesn't, a solver who divides in `numeric` would fail on 1/3-type values;
  worth confirming the tolerance or asking for rounding to, say, 4 places.
- **0089 data relies on numbers under 100.** "Two digits" for aisles and bins is only well
  defined up to 99; the old "numbered 1 to 99" line was dropped as the data never goes higher.
- **0106 has 4 traps and 1 alt, 0103 1 alt.** Within CONTENT's guidance (3–6 traps), noted only
  because they are at the low end.
- **0086 and 0107 keep their old worked examples** (3/10 March referral; the 1099/599 viewer). They
  are not sample rows, but they come from the old statements, so the reviewer may want them
  freshened.

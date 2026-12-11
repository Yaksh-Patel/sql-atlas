# Chunk 17, block A (problems 0001 to 0027): statement and hint rewrite log

Written 2026-12-11 for the chunk 18 hostile review. Only the statement body and `hints` of each
`problem.md` changed; every other front-matter field and every other file is byte-for-byte as it
was (checked by script against a copy taken before editing). `npm run build:problems -- --check`:
107 problems, 0 errors, 0 warnings.

Word counts are body words (output table included), measured with `wc -w` on the text after the
front matter. Medians, before → after: Easy (14) 165.5 → 170; Medium (12) 236.5 → 243; Hard (1)
147 → 240. The old early statements were already short, so adding a worked example to each one
lengthened most of them; the long Mediums (0019, 0024, 0025, 0027) got shorter.

Common changes, not repeated below: every SQL fragment in a body (`status = 'delivered'`,
`ROUND(…, 2)`, `ORDER BY …`, `::date`, `INTERVAL`, `<=`, `×` formulas) is now words; the
"**Output columns**, in this order:" line is gone (the table alone, as in the 0094 rewrite); the
order line names the columns in words; every hint 1 and 2 is words only (SQL keywords such as
`GROUP BY`, `LEFT JOIN`, `COUNT(DISTINCT …)`, `LAG`, `NOT EXISTS`, `COALESCE` moved out or into
hint 3); hint 3 keeps only the line or two that carry the idea.

## Per problem

**0001** Delivered revenue by payment method (easy, 120 → 140). Kept: only `delivered` counts;
NULL method → `unknown`; one row per method with a delivered order. New: "orders, not customers"
in the `orders` row (test 05); "no delivered orders means no rows" (test 03, was implicit).
Worked example: two NULL-method delivered orders of 10.00 and 15.50 → `unknown`, 2, 25.50
(tests 02/04). "Not cancelled isn't delivered" moved to hint 1.

**0002** Top-two products per category (medium, 141 → 168). Kept: revenue = quantity times
`unit_price` (price paid, not `list_price`); unsold products left out; two highest *distinct*
amounts per category, ties all kept. Worked example: 300, 300, 250, 100 → 3 products (tests
02/03). New line: a category with one or two sold products returns all of them (test 04, was
implicit). DENSE_RANK named only in hint 3.

**0003** Longest activity streak (hard, 147 → 240). Kept: active = any event on the UTC date;
streak = consecutive calendar dates; longest per user, earliest on a tie; order by `streak_days`
desc then `user_id`. Made explicit (were only in tests): 23:59 and 00:00 are different dates
(test 06), streaks cross month ends incl. 29/28 Feb (test 03) and New Year (test 04), a user never
active two days running gets 1 day from their first date (test 07). Worked example: 1–3 and 6–7
March → 1 March, 3. "Several events on one date are one day" (test 02) is in hint 1 and follows
from the definition.

**0004** Department headcount and pay (easy, 189 → 190). Kept: current = `left_on` NULL;
NULL department isn't a department; headcount ≥ 3 ("at least 3"); avg rounded to 2 places;
leavers count for nothing. Worked example: 4 current + 1 leaver → headcount 4, leaver out of the
average; 2 current + 3 leavers → left out (test 02). "If none qualifies, no rows" (test 05). The
"why small departments are left out" context sentence kept.

**0005** Employees and their managers (easy, 143 → 153). Kept: `manager_id` → manager's
`employee_id`; NULL for CEO and unrecorded manager (blank manager name); names can repeat; every
employee once. Worked example: Owen (4) with manager 2 = Matthias → 4, Owen, Matthias; CEO blank
(tests 01/03).

**0006** Accounts quiet in March (easy, 148 → 175). Kept: no transaction in March 2025, NULL
`account_id` belongs to no account, other months don't matter, never-transacted accounts are
quiet. The window is now stated as 00:00:00 1 March up to but not including 00:00:00 1 April
(test 04's three edges). "March of another year" is explicit (test 05). Worked example: 28 Feb +
1 April 18:00 → quiet; 21:47 on 31 March → not (tests 01/03). "If every account was active, no
rows" (test 06). The NOT IN/NULL warning lives in hint 1 (in words) and hint 3.

**0007** Credits, debits and net flow (easy, 185 → 188). Kept: `direction` decides sign;
amounts positive; NULL account left out; totals 0 not NULL; debits shown positive; net negative
when more out. Worked example: a single debit of 12.00 → 0, 12.00, -12.00 (test 05, verbatim from
its checks line).

**0008** Five longest documentaries (easy, 169 → 175). Kept: genre `documentary`, years 2015–2019
both included; NULL runtime left out; top five; fewer than five → all; order and cut-off
tie-break both by runtime desc then `title_id` asc; never more than five rows. Worked example:
three titles tied at 112 for 5th–7th → only the lowest id (test 02). The `ORDER BY … LIMIT` SQL
from the old body moved to hint 3.

**0009** Unique viewers per title (easy, 150 → 163). Kept: plays per viewer vs unique viewers;
unplayed titles with 0 and 0; one row per title. Worked example: three plays by viewer 3 + one by
viewer 7 → 2 viewers, 4 plays (sample title 501); unplayed → 0, 0 (tests 03/04).

**0010** Late deliveries (easy, 184 → 183). Kept: late = delivered on a later calendar date; any
time on the promised date is on time, 00:00 next day is late (test 02); in-transit left out
(test 05); `days_late` whole calendar days, day after = 1. Worked example: promised 30 Jan,
handed over 18:30 on 2 Feb → 3 days (covers tests 03 month end and 04 evening, both traps).
`days_late` "as an integer" became "as a whole number".

**0011** Drivers at two depots (easy, 135 → 138). Kept: depot 2 and depot 4, at least one run
each, other depots don't matter either way, no duplicates. Worked example: 3 Harbourside + 2
Millbrook runs → listed once; 2 Millbrook + 1 depot-1 run → not (tests 02/04). The `depot_id = 2`
expressions became "`depot_id` 2".

**0012** No-show rate by provider (easy, 173 → 162). Kept: finished = `completed` + `no_show`;
cancelled and scheduled out of both parts; percentage rounded to 1 place; provider with nothing
finished left out. "Round only the final percentage" is now carried by the worked example: 1 of 3
= 33.3 and 1 of 16 (6.25) = 6.3 (tests 03/06). New: no no-shows → 0 (test 05, was implicit).

**0013** Unique patients per clinic (easy, 177 → 167). Kept: same clinic + emails equal ignoring
case and leading/trailing spaces; no other cleaning; each NULL email is its own patient; a person
at two clinics counts at each. Worked example: `' Mina.Rao@example.com'`,
`'mina.rao@example.com '` and two NULLs → 3 (tests 02/03/04).

**0014** Valid clicks per campaign (easy, 141 → 135). Kept: valid = `is_bot` false; every
campaign, 0 never NULL; names repeat, each id its own row. Worked example: 3 clicks with 1 bot →
2; only bots or never clicked → 0 (tests 02/03/05). The ON-vs-WHERE explanation is hint 2, in
words.

**0015** Above-average spend campaigns (easy, 162 → 173). Kept: 2025 = 1 Jan to 31 Dec both
included (test 03); NULL spend out of the average and the result (test 04); strictly greater
(test 02); order by spend desc then `campaign_id`. Worked example: 1,000/2,000/3,000 → only 3,000;
a lone billed campaign equals its own average (test 06, now stated).

**0016** Daily active users by platform (easy, 171 → 194). Kept: window 10–16 June 2024 in UTC,
now stated as 00:00 10 June up to but not including 00:00 17 June (test 02); active = ≥ 1 event
on that platform that date; a user on two platforms counts on each (test 03); no zero rows;
order by date then platform alphabetically (test 06 lists android, ios, web). `activity_date` "a
date, not a timestamp at midnight" kept. Worked example: two web events and one iOS event on
10 June → 1 web, 1 iOS.

**0017** Monthly revenue year to date (medium, 234 → 227). Kept: delivered only; month of UTC
`ordered_at`; every month from first to last delivered month incl. empty ones at 0; other
statuses never add months (test 06); no delivered orders → no rows (test 07); `month` a date;
YTD restarts each January; change compares with the previous calendar month, January vs
December, NULL for the first month; no rounding. Worked example: Dec 556.00, Jan 92.20, Feb
nothing → Jan 92.20/92.20/-463.80, Feb 0/92.20/-92.20 (sample data; shows reset, empty month,
January vs December).

**0018** Second order within 30 days (medium, 219 → 231). Kept: cancelled ignored, other statuses
count; first/second = two earliest counted orders, same-moment orders are still two (test 05);
gap in calendar days between UTC dates; ≤ 30 qualifies. Worked example (three cases): 09:00 1 Mar
→ 18:00 31 Mar = 30, qualifies (tests 02, timestamp trap); 23:30 → 00:15 = 1 (test 03); same date
= 0. New explicit line: a quick third order doesn't qualify anyone (test 07; was implicit in
"second order").

**0019** Note-sharing funnel (medium, 317 → 258). Kept: cohort window now 00:00:00 1 March up to
but not including 1 April (test 05); others and their events ignored; events count whenever they
happened; steps count users; step 1 includes no-event users (test 08); step 3 = share strictly
later than the *first* note, a share before doesn't count but a later one does. The old "even if
the user also shared earlier" is now the worked example: share 9 Mar, first note 11 Mar → step 2;
share again 12 Mar → step 3 (tests 03/04). Rates: rounded to 1 place, 5 of 7 = 71.4 (the old
`ROUND(100.0 * …)` formula); base 0 → NULL, counts 0, still exactly one row (tests 06/07). The
`numeric` type note dropped: numbers compare by value.

**0020** Weekly cohort retention (medium, 261 → 253). Kept: Monday–Sunday UTC weeks; cohort week
= Monday of the signup week (the `date_trunc` reference became words); week 1 = whole calendar
week after, 00:00 Monday up to not including the next Monday (test 04); signup-week and later
activity don't count (test 03); empty cohorts appear with 0 and 0.0 (test 02); order by
`cohort_week`. Worked example: cohort 1 Jan 2024, Sunday 22:30 signup back at 08:00 on 8 Jan →
retained; 3 Jan signup active only 4–5 Jan → not (tests 01/05); 2 of 3 = 66.7. The year boundary
(test 06) is covered by "the whole calendar week right after"; the week-number warning is in
hint 1.

**0021** Seven-day average of debits (medium, 227 → 234). Kept: debits only, all accounts; daily
total per UTC day, 0 when none; average over that day and six before, always seven, reaching into
February (1 March covers 23 Feb–1 Mar, test 02); 31 rows; both columns rounded to 2 places;
`day` a date; order by day. Worked example: one 700.00 debit on 10 March → 100.00 for 10–16
March, 0 from 17 March (test 03).

**0022** Loan status at year end (medium, 219 → 231). Kept: latest change at or before the close
of 31 Dec 2024; 23:59:59 counts, midnight 1 Jan doesn't (test 05, now explicit); loans existing
only after 2024 left out; statuses go backwards; `change_id` not in `changed_at` order (backdated
corrections); same-moment tie → higher `change_id`; `status_since` a timestamp; one row per
loan. Worked example: ids 90012/90013 at the same moment → `defaulted`; active since 1 Mar 2024,
arrears 6 Jan 2025 → `active` (sample loans 303 and 304).

**0023** Paid above department average (medium, 213 → 222). Kept: current staff only, in the
average and in the result; NULL department belongs nowhere; names repeat, id is the department;
strictly greater, against the exact average; both money columns rounded to 2 places; `above_by`
from the exact average. Worked example: Leeds Engineering 72,000.00 / 64,500.00 / 88,000.50 +
a 120,000.00 leaver → average 74,833.50, one person above by 13,167.00 (sample department 10).

**0024** Largest pay rise (medium, 285 → 257). Kept: earliest record isn't a rise; changes
follow `effective_on`, not `record_id` (back-filled); percentage of the previous salary (the
`×` formula became words); rise = above zero; cuts and unchanged aren't rises; best by
percentage, earlier on an exact tie; employees with no rise left out; `rise_pct` rounded to 2
places. New: "the next change is measured from them" (a rise after a cut, test 06). Worked
example: 50,000→55,000 (2018) and 55,000→60,500 (2020) both 10% → 2018, 10.00 (sample employee 6,
test 03). Salaries "whole currency units" kept; "`int`" dropped (hint 2 says whole numbers).

**0025** Median watch time by genre (medium, 331 → 267). Kept: NULL duration neither a play nor
zero; a 0 duration is real (test 05, now explicit); genre from the title; every play on its own
(test 03); continuous percentiles at position 1 + p(n − 1), linear interpolation (now in words:
"1 plus p times one less than the number of plays"); minutes rounded to 2 places, round only the
final minutes; genres with no known plays left out. Worked example: drama 1,200/3,000/5,400/6,100
s → median 70.00, p90 98.17 (the sample's drama genre; it replaces the old abstract "position
2.7" and "four plays at 3.7" examples).

**0026** Monthly plays by device (medium, 239 → 252). Kept: four devices; month of UTC
`started_at`; half-year from 00:00 1 Jan up to not including 00:00 1 July (test 03); other years
ignored (test 02); exactly six rows incl. empty months (tests 05/06); counts 0 never NULL (test
04); `month` a date; order by month. Worked example: January 2025 sample row → 2025-01-01, 2, 1,
0, 1, 4 (shows both January edges).

**0027** Depot on-time vs network (medium, 367 → 290). Kept: depot = `origin_depot_id`; March by
`promised_date` 1–31 March whenever delivered (test 06); on time = delivered on or before the
promised date at any time, 00:00 next day late; in-transit out of every figure; network weighted
by shipments, not an average of depot rates; gap from the exact rates, rounded after subtracting;
all three rounded to 1 place; depots with no March deliveries out; none → no rows. Worked
example: 1 of 7 and 5 of 7 → 14.3, 71.4, network 42.9, gap 28.6 from 71.43 − 42.86 (test 07,
replaces the old "compute the difference first, then round it" warning). The "depots with no
shipments at all" clause folded into "one row per depot with at least one delivered shipment".

## For the reviewer

- **Hints render as plain text.** `src/routes/problems/[slug]/+page.svelte` prints each hint with
  `{h}`, not through markdown, so backticks in hints (allowed by the brief, used in many files)
  show as literal backtick characters on the page. Either render hints as inline markdown or
  drop backticks from hints. I kept backticks only for column/table names, as the existing files
  did, and wrote hint-3 SQL without backticks.
- **0003 timing gate is close to its limit.** One `--check` run (while other agents were also
  building) failed with `alt/self-join-ends.sql` taking 1074 ms on `tests/09-larger-dataset.gen.ts`
  (limit 1000 ms). The runs after it passed. Not caused by this chunk (no SQL or data
  changed), but it may flake in CI.
- **0019 has no row-order sentence.** It returns exactly one row (`ordered: false`), so the
  "Row order doesn't matter" line would add nothing; left out, as before.
- **Worked examples reuse sample or hidden-test values** in most problems (e.g. 0001 uses test
  02's 10.00 and 15.50; 0017, 0022, 0023, 0025 and 0026 use sample rows). This gives away a few
  answer rows of the sample. 0094's model rewrite does the same kind of thing; flagging in case
  the reviewer prefers invented numbers.
- **Medium median is still 243 words against a target of about 200.** The Mediums in this block
  each test 6 to 9 separate rules (window edges, empty groups, NULL handling, tie-breaks,
  rounding order), and I kept every one in words rather than dropping any. 0027 (290) and 0025
  (267) are the longest.
- **0016, 0006, 0019, 0020, 0026 window edges** are written as "from 00:00 on X up to, but not
  including, 00:00 on Y". The tests only use whole seconds, so this matches the old "to the end
  of 31 March" wording on all test data.

# Chunk 18: hostile review, merged findings for Yaksh

Written 2026-12-11. Two Fable 5.2 reviewers (both confirmed `claude-fable-5-2`) went through all 107
problems. Full detail (probe SQL, build lines, proposed test rows) is in `review-a.md` (0001–0054,
ids like A-H1) and `review-b.md` (0055–0107, ids like B-5). Each "wrong answer accepted" below is
**confirmed** by a build: the probe, run as a trap, "passes every test". 0019's two were also
re-run on the untouched problem by the main session.

**Headline:** no correct answer is rejected anywhere (numeric/float/integer variants and other
query shapes were run as alts across all 107). The holes are all the other way: plausible wrong
answers that pass because no hidden test has the data to catch them. 46 problems are clean.

## Group 1: add hidden tests and traps, nothing the learner sees changes

Each fix is a new hidden test (or rows added to one), plus the probe kept as a trap. **The
expected output of existing tests does not change.** Recommended: approve as a group.

**"Month of any year" accepted** (filtering by month number alone):
0016, 0019, 0027, 0055, 0059, 0060, 0062, 0067, 0070, 0077. (A-H2, A-H3, A-M5, B-1)

**Boundary moments accepted:**
- 0019: a share at the same moment as the first note passes, though the statement says "strictly
  later" (A-H1).
- 0044: a return on 1 January 2025 is counted as 2024 (inclusive year end) (A-H4).
- 0028: another appointment at the same moment as the no-show counts as the rebooking (A-M1).

**Rounding used too early accepted:**
- 0015, 0023: comparing with the rounded average (A-M6, A-M2).
- 0024: ranking on the rounded percentage (A-M3).
- 0062: the 90% rule on the rounded percentage, and ordering by the unrounded share (B-2, B-3).
- 0067: ordering by the rounded share (B-11).

**Other filters never tested:**
- 0098: a fixed list of the three open statuses in the sample passes (B-4).
- 0058: suppressions dated after the report are never tested (B-7).
- 0100: comparing only same-day appointments passes (B-8).
- 0084: taking the cut-off from `ended_at` passes (B-9).
- 0082: the `plan` tie-break is never tested (B-10).

Note: the 0062 test builds rows with `generate_series` rather than `VALUES`. The build accepts it;
I'd move those rows into test 09's generator instead, to keep the house style.

## Group 2: fixes that change an existing test's expected output

- **0086** (B-5, B-6): a session at the same moment as the assessment passes, and so does an
  assessment at 00:00 on day 15. The fix adds rows to tests 04 and 08, so their expected output
  grows. Nothing the learner sees changes. Recommended: approve.

## Group 3: statement wording (the learner sees these)

- **0022** (A-M4) `status_since` when a status repeats (`active`, then `active` again): the
  latest change (what the tests want) or the start of the run ("active since")? Proposed: the
  output table says "the `changed_at` of that latest change, even when the change before it
  recorded the same status", plus a test and trap. Recommended.
- **0059** (B-13) "…whenever it was delivered, **or** if it hasn't been delivered yet" reads as
  "every undelivered shipment counts". → "…whenever it was delivered **and even** if it hasn't
  been delivered yet." Recommended.
- **0081** (B-25, your lead) a 0.00 purchase makes the reference divide by zero. Smallest fix: add
  "Every amount is more than 0." to the statement. Recommended over changing the reference.
- **0021** (A-L1) should debits with no `account_id` count? The statement says "across all
  accounts"; 0006/0007/0037/0051 leave those rows out. Proposed: say they count, plus a test.
- **0035** (A-L3) sort by rounded or exact `lift`? Tests agree with both today. Proposed: name it.
- **0013** (A-L5) an empty-string email: neither the statement nor the tests cover it. Proposed:
  a data note.

## Group 4: your call, no clean data fix

- **0066** (B-12) leaving out the final `ORDER BY` passes, because Postgres happens to sort for
  the ordered `STRING_AGG`. No test row can catch it. Options: accept, or add a line under
  Common mistakes in `explanation.md`. Recommended: the explanation line.
- **0003** (A-L2, your lead) `alt/self-join-ends.sql` takes ~470–525 ms on test 09 against 2–5 ms
  for the reference (gate 1,000 ms; it hit 1,074 ms once under load). Options: drop the alt
  (changes nothing) or halve test 09 (changes its output). Recommended: drop the alt.
- **0071, 0080** (B-30, B-31) explanations quote numbers no longer in the statement; still
  correct. Recommended: reword to the new examples.

## Group 5: Lows. Recommended: skip now, hand to chunk 19 as candidate traps

Far-fetched wrong answers that pass: 0057, 0079 (removing every space), 0063 (over-eager
cleaning), 0064 (lower-casing the key), 0088 (0 or "none" as a skip), 0061 (loose clock parsing),
0081/0067 (requiring `account_id`). Caught only by the generated test: 0105, 0107, 0095.
Untested edges where the tests agree with both readings: 0051 (midnight 1 Jan), 0089 ("two
digits" past 99), 0072 (grand total when nobody is current), 0101 (order with no lines), 0099
(negative amounts), 0047 (rounding can't matter), 0040 (blocks across days can't happen), and
`<= '… 23:59:59'` passing in 0006, 0016, 0019, 0022, 0026, 0051 (all test times are whole seconds).

## Leads closed with no change

- 0097: no rounding rule needed (numeric and `real` answers both pass within the tolerance).
- 0094: worked example correct (110 / 5,100 = 2.16%).
- 0060: the 1 s gate didn't trip in several builds.

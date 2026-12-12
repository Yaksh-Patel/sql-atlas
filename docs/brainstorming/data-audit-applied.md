# Test-data audit: fixes applied (2026-12-12)

Applies the plan Yaksh approved on 2026-12-12 for the 22 clashes in `data-audit.md`, plus one
change to 0013 (blank emails count as no email). Numbers below are the audit's entry numbers.

## Rows fixed (no expected output changes)

| # | Problem | What changed | Where |
|---|---|---|---|
| 7 | 0022 | Loan 352 gets its issue row `(90900, 352, 'active', '2024-01-15 09:00:00')`. The generator never records an issue row late (`issue: true` on the first push; the `rand()` call is kept, so the stream is the same). | `0022-loan-status-at-year-end/tests/09-status-recorded-again.sql`, `tests/08-larger-dataset.gen.ts` |
| 9 | 0022 | Changes after 2025 are dropped before ids are given out (`recorded.filter((c) => c.at < Date.UTC(2026, 0, 1))`). | `0022-…/tests/08-larger-dataset.gen.ts` |
| 10 | 0051 | Row 74012 moved to `2024-12-31 23:59:59` (description `Year-end sale`, was `January sale`); checks line now says late on 31 December 2025 counts and late on 31 December 2024 doesn't. Generator line 49: the out-of-year purchase window is now January to February 2024 (one `rand()` call, as before). | `0051-card-spend-quartile-movers/tests/05-half-year-edges.sql`, `tests/09-larger-book.gen.ts` |
| 11 | 0070 | Row 5112 moved to `2023-03-20 15:30:00`; checks line says "March 2023 or March 2024". | `0070-every-clinic-every-visit-type/tests/02-month-edges.sql` |
| 12 | 0075 | `START` is 22 February 2025 (a Saturday), so the last cup's withdrawals stay in 2025. | `0075-first-round-pairings-by-seed/tests/08-a-season-of-cups.gen.ts` |
| 13 | 0015 | Campaigns 5 and 6: spend 15,000.00 and 20,000.00 (were 60,000.00 and 90,000.00). | `0015-above-average-spend-campaigns/tests/10-later-years-and-ties.sql` |
| 15 | 0007 | Row 70005 (NULL account, `Returned payment`) is a `credit`. | `0007-credits-and-debits-per-account/tests/03-unmatched-payments.sql` |
| 16 | 0051 | Row 75008 (NULL account, `Returned payment`) is a `credit`. | `0051-…/tests/06-repayments-and-other-accounts.sql` |
| 18 | 0087 | Generator clamps `left_on` to `hired_on` when it would fall before it (no extra `rand()` call). | `0087-mandatory-training-still-to-do/tests/08-whole-company.gen.ts` |

0021 test 09 (an unmatched debit, named in its statement) stays as the one deliberate exception
to the finance rule, as the audit noted.

## Domain wording loosened (rows kept)

| # | Problem(s) | Domain file | Change |
|---|---|---|---|
| 1, 2, 3 | 0100, 0086, 0070 | `healthcare.md` | The quarter-hour rule moved out of the timestamps line into its own bullet: clinics open 07:00 to 21:00 and most appointments start on the quarter hour then, but a clinician can fit a patient in at any minute, the out-of-hours service books slots at any time of night (a late slot can run past midnight), and an appointment booked without a time is stored at 00:00. "No slot runs past midnight" removed; the inpatient note now says "unlike most appointments, they routinely cross midnight". |
| 4 | 0098 | `logistics.md` | `shipments.status`: the four values are the core list; tracking adds statuses (`customs_hold`, `awaiting_collection`, …), so the list is open-ended. |
| 5 | 0082 | `streaming.md` | `viewers.plan` gains a `duo` tier (2 screens) for problems that need a fourth plan; the screen-limit list adds `duo` 2 and says two plans can share a limit, so a limit doesn't identify a plan. |
| 6 | 0027 | `logistics.md` | The depot list is examples, not a fixed set; two depots can share a name, so identify a depot by `depot_id`. |
| 8 | 0093 | `hr.md` | Absences can run into 2026 or lie wholly in it (leave is booked ahead), with `starts_on` and `ends_on` as late as the summer of 2026; still the one exception to dates ending in 2025. |
| 14 | 0023 | `hr.md` | `departments.name` list gains `Legal`. 0023's rows are unchanged. |
| 17 | 0088 | `marketing.md` | A skip is JSON `null` in any version; a skipped text question (`plant_condition`, `heard_from`, `comments`) can also be an empty or all-spaces string, in any version; a skipped `would_recommend` is `null`. (The brief said product-analytics; the survey rule lives in `marketing.md`.) |
| 19 | 0061 | `gaming.md` | Every *complete* line starts with the clock; a cut-off line can stop anywhere, even inside the clock (`[04:3`). |
| 20, 21 | 0053, 0080 | `e-commerce.md` | The 2.50 to 900.00 range is for order amounts (`orders.amount`) only. Product and unit prices are at most 900.00 but can go below 2.50 (small add-ons from 0.30). |
| 22 | 0028, 0040, 0070, 0086, 0100 | `healthcare.md` | `scheduled` means not yet marked: usually in the future, but a past slot stays `scheduled` until the desk updates it, so it can be dated before a `completed` one in the same data. |

## 0013: blank emails count as no email

- **Statement** (`problem.md`): "A record with no email can't be matched to anything, so it is a
  patient of its own; an email that is NULL, empty or only spaces counts as no email." The worked
  example is now `' Mina.Rao@example.com'`, `'mina.rao@example.com '`, one NULL email and one
  `'  '`: 3 patients.
- **Hints**: hint 2 says a blank email is no email too and must be turned into NULL first; hint 3
  is `COUNT(DISTINCT NULLIF(lower(trim(email)), '')) + COUNT(*) FILTER (WHERE NULLIF(trim(email), '') IS NULL)`.
- **Reference** (`solution.sql`): the same two terms.
- **Alts**: `coalesce-to-record.sql` keys on `COALESCE(NULLIF(lower(trim(email)), ''), 'no email #' || patient_id)`;
  `distinct-then-count.sql` uses `NULLIF(lower(trim(email)), '')` and keeps blank records apart by `patient_id`.
- **Explanation**: approach SQL and wording updated; a new common mistake, "handling NULL but
  not blank emails".
- **New test** `tests/09-blank-emails.sql`: clinic 6 has two `''`, one `'   '`, one `' '`, one
  NULL, two spellings of one real address and one other address (7 patients); clinic 7 has one
  `' '` and one real address (2).
- **New traps**: `traps/blanks-merged.sql` (the old reference: blanks trim to `''` and merge) and
  `traps/spaces-not-blank.sql` (`NULLIF(email, '')` before `trim`: empty strings handled,
  all-spaces ones still merge). Both are caught by test 09.
- **Domain** (`healthcare.md`): when the patient gave no email it is NULL, or the form saved it
  empty or only spaces; a blank email means no email, the same as NULL, never an address two
  records share.
- Existing tests 01 to 08 have no blank emails; their expected outputs are unchanged (below).

## Checks

1. **Before build**: `npm run -s build:problems -- --out …/scratchpad/auditfix/before`: 107
   problems, 0 errors, 0 warnings.
2. **Check build**: `npm run -s build:problems -- --check --matrix`: 107 problems, 0 errors, 0
   warnings. Every trap is caught. For the seven problems whose rows changed (0007, 0015, 0022,
   0051, 0070, 0075, 0087), the audit's `whatif.mts` was run with the pre-edit tests (taken from
   the before build) against the edited ones: every trap is caught by exactly the same tests as
   before, and every edited test's expected output is unchanged. 0013 now has 9 tests and 8
   traps, all caught.
3. **Before/after expected outputs**: built to `…/auditfix/after`; a script
   (`…/auditfix/compare.py`) compared all 931 tests that existed before: **0 changed**. 10 of
   them have changed data (the rows above) with the same expected output. One new test:
   0013 `09-blank-emails`. 0023 was not touched.
4. **Audit checker re-run** on a fresh dump of every test:
   - with the original rules: every row-fix clash (7, 9, 10, 11, 12, 13, 15, 16, 18) is gone; the
     rest are the domain-wording items (expected, since those rows were kept) and 0013's new blank
     emails (allowed by the new healthcare wording);
   - with the rules updated to the new domain wording: **none of the 22 clashes remain**. What
     is left is what the audit already listed as not clashes: the 0021 and 0035 statement
     overrides and the 0057 and 0089 near-misses.

Scratch files (cleared on reboot): `/private/tmp/claude-501/s/927736525878/scratchpad/auditfix/`
(`before/`, `after/`, `compare.py`, `check.log`, `recheck/check-new.mjs` and its outputs).

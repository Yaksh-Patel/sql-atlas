# Test data vs domain conventions: audit (2026-12-12)

Every test of all 107 problems (`tests/*.sql`, every `*.gen.ts` run, samples included) was loaded
into PGlite and checked against the rules in its `problems/_domains/<domain>.md`. That covers the
rules added today and the older ones: id ranges, enum values and their case, year ranges, NULL
rules, value ranges, uniqueness, and structural rules (no cycles, no overlaps, a loan's first row,
reply rules, FIFO stock, and so on). Every candidate was then checked against its statement for an
override.

Where a fix changes rows, it was run in a scratch copy. The reference was re-run on the edited
test, and every trap and alt was graded again, before and after the edit. "Verified" below means
that was done. Nothing under `problems/` was edited.

**The known lead (0101, an order with no lines) is clean.** No test of 0101 or 0035 (the two
problems with both `orders` and `order_items`) has an order without a line, so the new e-commerce
rule holds. The other rules added today also hold everywhere:

- no `left_on` after 2025;
- no applicant email with a space inside;
- no two current onboarding steps share a name, even after trimming and lower-casing;
- a bundle's `list_price` is NULL only in 0053, which the new rule now allows.

The rule that ids can run against time, the rule that touches can share a moment, and the rule
that non-physio visits can carry a `referral_id` only loosen the conventions, so no data can break
them.

**Totals: 22 clashes in 20 problems** (6 need a decision, 16 can be fixed in the rows or in the
domain's wording), plus 2 overrides by statements and 2 near-misses that don't count.

## How to read the ranking

The domain files are for authors and are never shown to learners. So a clash hurts most when a
trap is caught *only* by the rows that break the rule. Under the domain's rules, that trap is a
correct answer, so the domain and the tests disagree about what counts as wrong. Those six come
first. Moving the rows back inside the rules would leave those traps uncaught, and gate 5 (every
trap fails at least one test) would then fail the build. Each of them needs a choice: say it in the
statement, loosen the domain, or drop the test and its trap. Next come structural contradictions,
then rows that break a rule but change no answer, and last, rules that are only implied.

---

## A. Clashes that need a decision (a trap depends on the rows that break the rule)

### 1. 0100 Double-booked clinicians, test 09 `across-midnight` (rows 5801 to 5805)

- **Rows:** 5801 at `2025-03-10 23:40` for 45 minutes and 5803 at `2025-03-11 23:40` for 15
  minutes, both starting off the quarter hour and running past midnight. 5802 at `00:10` and 5805
  at `00:00` start before opening time.
- **Rules broken** (healthcare): "appointments start on the quarter hour", and "Clinics open
  07:00 to 21:00, so no slot runs past midnight."
- **Override in the statement:** none. It even says nothing about late slots. Side note: its own
  example, 10:40 and 10:20, is not on the quarter hour either.
- **Trap at stake:** `same-day-pairs-only` is caught only by test 09. Under the domain it is
  correct.
- **Smallest fix:** a statement sentence for 0100, for example "The out-of-hours service books
  slots at any minute, and a late slot can run past midnight." Expected outputs unchanged. Or drop
  test 09 and the trap: 8 tests stay, against a medium minimum of 7, and the other tests are
  unchanged.

### 2. 0086 Referral to first session on time, test 04 `last-day-of-each-window` (rows 5311, 5313)

- **Rows:** `2025-06-17 00:00:00` (an assessment) and `2025-07-02 00:00:00` (a session).
- **Rule broken** (healthcare): "Clinics open 07:00 to 21:00".
- **Override in the statement:** none.
- **Trap at stake (verified):** moving both rows to 07:00 leaves the expected output unchanged,
  but then `day-15-at-midnight-in-time` and `day-29-at-midnight-in-time` are caught by no test.
- **Smallest fix:** loosen healthcare with one line that also covers entry 3, for example
  "Appointments start on the quarter hour within opening hours; one booked without a time is
  stored at 00:00." Expected outputs unchanged. Or drop the two traps and move the rows to 07:00
  (verified unchanged).

### 3. 0070 Every clinic, every visit type, test 07 `midnight-edges` (rows 5601, 5602)

- **Rows:** `2025-03-01 00:00:00` and `2025-04-01 00:00:00`.
- **Rule broken:** "Clinics open 07:00 to 21:00".
- **Override in the statement:** not as such. The statement names the 00:00 boundary ("up to, but
  not including, 00:00 on 1 April"), and chunk 19's decision (Group 2, item 2) approved a test at
  exactly that moment.
- **Traps at stake:** `march-first-midnight-excluded` and `april-first-midnight-included` are
  caught only by test 07.
- **Smallest fix:** the same healthcare line as entry 2. Expected outputs unchanged.

### 4. 0098 Shipments still open at the end of March, test 08 `statuses-not-in-the-sample` (rows 50801, 50803, 50805)

- **Rows:** `status` values `customs_hold` and `awaiting_collection`.
- **Rule broken** (logistics): "`shipments.status` … lower snake case: `in_transit`,
  `held_at_depot`, `out_for_delivery`, `delivered`."
- **Override in the statement:** none. "A shipment is open unless its status is `delivered`"
  doesn't say other values exist.
- **Trap at stake:** `sample-open-statuses-only` is caught only by test 08. It lists the three
  open statuses, and the sample already shows all four domain values, so under the domain that
  trap is right.
- **Smallest fix:** a statement sentence, for example "Tracking adds new statuses from time to
  time, so expect values you haven't seen." Or loosen the logistics list to say it is open-ended.
  Expected outputs unchanged. Rewriting the rows to domain values would leave the trap uncaught.

### 5. 0082 New subscriptions against the same days last year, test 11 `plans-with-the-same-screen-limit`

- **Rows:** `plans ('duo', 2)`, and subscriptions on plan `duo` (1102 and two more).
- **Rules broken** (streaming): "`viewers.plan`: `basic`, `standard`, `premium`", and
  "`screen_limit` … `basic` 1, `standard` 2, `premium` 4".
- **Override in the statement:** implied only ("one row for every plan in `plans`"; "Order by the
  plan's `screen_limit` …, then by `plan`").
- **Trap at stake:** `tie-broken-the-wrong-way` is caught only by test 11. With the three domain
  plans, screen limits never tie.
- **Smallest fix:** a statement sentence, for example "`plans` can hold tiers beyond the usual
  three, and two tiers can share a screen limit." Or loosen streaming. Expected outputs unchanged.

### 6. 0027 Depot on-time rate vs the network, test 11 `nothing-on-time` (row `depots (3, 'Northgate')`)

- **Rule broken** (logistics): "Depots: 1 Northgate, 2 Harbourside, 3 Fenwick Road, …" (a fixed
  name per id).
- **Override in the statement:** none. The output shows `depot_name`.
- **Trap at stake:** `grouped-by-name` is caught only by test 11. With the fixed names, grouping by
  name is safe.
- **Smallest fix:** a statement sentence, "Depot names aren't unique (a renamed depot can share a
  name), so key on `depot_id`." Or loosen the domain's depot list. Expected outputs unchanged.
  Renaming the row to `Fenwick Road` would change test 11's `depot_name` and leave the trap
  uncaught.

## B. Structural contradictions (fix the rows)

### 7. 0022 Loan status at year end: a loan's first row is not `active`

- **Rows:**
  - test 09, loan 352: rows 90903 to 90905 start with `in_arrears`.
  - test 08 (generated): loan 374 (90905 `in_arrears` and 90932 `active`, both at
    `2025-02-05 15:58:26`) and loan 558 (91117 and 91135, both at `2025-06-19 08:16:42`). The
    issue row ties with a same-second change and was recorded late, so it got the higher id. Under
    the same-moment tie-break (higher `change_id` is later), the issue then comes second.
- **Rule broken** (finance): "a loan's first row is its issue (`active`)".
- **Override in the statement:** none.
- **Smallest fix (verified):**
  - test 09: add `(90900, 352, 'active', '2024-01-15 09:00:00')`.
  - test 08: never record the issue row late. Keep the `rand()` call so the stream is the same:
    `rec: c.at + ((late) => (c.issue ? 0 : late))(rand() < 0.08 ? … : 0)`, with
    `issue: true` on the first push.
  - Expected outputs unchanged (2 and 241 rows); every trap is caught as before.

### 8. 0093 Leave days with overlaps counted once: absences that start in 2026

- **Rows:**
  - test 01, the visible sample: row 15, `2026-01-05` to `2026-01-09`.
  - test 04: rows 306 (`2026-01-01` to `2026-01-09`) and 308 (`2026-01-01` to `2026-01-02`).
  - test 08 (generated, window to about February 2026): 158 absences start in 2026, and 7 end
    between April and July 2026 (for example 845, `2026-02-10` to `2026-06-15`).
- **Rule broken** (HR): "`absences.ends_on` can fall in early 2026 (leave booked across the new
  year), the one exception to dates ending in 2025."
- **Override in the statement:** partial. It allows absences that "run into 2026", but not leave
  that starts in 2026. Test 04's checks line says "leave wholly in … 2026 gives no row".
- **Smallest fix:** loosen the HR line, for example "Absences can run into, or lie wholly in, 2026
  (leave is booked ahead); the one exception to dates ending in 2025." Expected outputs
  unchanged. Changing the rows instead would break test 04's year-end spells: 306 sits right after
  305, which falls on 31 December.

## C. Rows that break a rule but change no answer (fix the rows)

### 9. 0022 test 08 (generated): 55 `changed_at` values in 2026 (up to `2026-09-22`)

- **Rule broken** (finance): "Timestamps are … between 2023 and 2025."
- **Override in the statement:** none. The generator's own comment says "across 2023-2025".
- **Smallest fix (verified, together with entry 7):** drop changes after 2025 before ids are
  given out (`recorded.filter((c) => c.at < Date.UTC(2026, 0, 1))`). Expected output unchanged
  (241 rows); traps unchanged.

### 10. 0051 Card spend quartile movers: purchases in 2026

- **Rows:**
  - test 05: row 74012 at `2026-01-01 00:00:00`.
  - test 09 (generated, line 49): 40 debits in January and February 2026.
- **Rule broken:** finance years 2023 to 2025.
- **Override in the statement:** none. "Nothing outside 2025 counts" assumes such rows exist but
  doesn't allow them. Chunk 19 decided against new out-of-range dates.
- **Smallest fix (verified):**
  - row 74012 → `'2024-12-31 23:59:59'`.
  - line 49's window → `at(Date.UTC(2024, 0, 1), Date.UTC(2024, 2, 1))`. It is still one
    `rand()` call, so the stream doesn't change.
  - Expected outputs unchanged; all 9 traps are caught by the same tests. Update test 05's checks
    line ("2024 and 2026 purchases").

### 11. 0070 test 02 `month-edges`: row 5112 at `2026-03-20 15:30:00`

- **Rule broken:** healthcare years 2023 to 2025. No override.
- **Smallest fix (verified):** → `2023-03-20 15:30:00`. Expected output unchanged.
  `march-of-any-year` is still caught by row 5111 (March 2024). Update the checks line, which
  mentions "March 2026".

### 12. 0075 First-round pairings by seed, test 08 (generated): 4 `withdrawn_at` values in 2026

- **Rows:** cups start weekly from 5 April 2025 for 40 weeks, so the last cups fall in early 2026.
- **Rule broken:** gaming years 2023 to 2025. No override.
- **Smallest fix (verified):** `START = Date.UTC(2025, 1, 22, 12)` (22 February 2025, also a
  Saturday). Expected output unchanged (418 rows); traps unchanged.

### 13. 0015 Above-average spend campaigns, test 10: campaigns 5 and 6 with spend 60,000.00 and 90,000.00

- **Rule broken** (marketing): "campaign spend ranges from 50.00 to 20,000.00". No override.
- **Smallest fix (verified):** 15,000.00 and 20,000.00. Expected output unchanged.
  `average-of-all-years`, `window-then-year-filter` and the other traps are still caught by
  test 10.

### 14. 0023 Paid above department average, tests 09 and 10: department `(20, 'Legal', 'Leeds')`

- **Rule broken** (HR): "`departments.name`: `Engineering`, `Design`, `Finance`, `People`,
  `Sales`, `Operations`." No override.
- **Smallest fix (verified):** `Sales` in test 09 and `People` in test 10. **The expected output
  changes** in `department_name` only: employee 6 in test 09, employees 5 and 6 in test 10 (`Legal`
  becomes the new name). Traps unchanged.

### 15. 0007 Credits and debits per account, test 03: row 70005 `(NULL, 'debit', 20.00, 'Returned payment')`

- **Rule broken** (finance): "`transactions.account_id` is NULL for a payment the bank received but
  hasn't matched to an account yet".
- **Override in the statement:** none ("payments the bank couldn't match").
- **Smallest fix (verified):** make it `'credit'`. Expected output unchanged; `keeps-unmatched` and
  the other traps are still caught.

### 16. 0051 test 06: row 75008 `(NULL, 'debit', 5000.00, 'Returned payment')`

- **Rule broken:** the same rule as entry 15. No override.
- **Smallest fix (verified):** `'credit'`. Expected output unchanged; traps unchanged.
- **Alternative for entries 15 and 16:** loosen finance so unmatched rows can go either way. That
  would also cover 0021 (see the overrides) but undo chunk 19's reason for rejecting 0081 F-11.

### 17. 0088 Survey answer rates: text questions in versions 1 and 3 skipped as JSON `null`

- **Rows:**
  - test 04: response 44, v3 `"comments": null`.
  - test 06: response 66, v3 `"heard_from": null`.
  - test 07 (generated, line 49 picks `'null'` among the v1/v3 text skips): 63 v1 `comments`,
    12 v1 `plant_condition`, 91 v3 `comments` and 12 v3 `heard_from` nulls.
- **Rule broken** (marketing): "A skipped question is JSON `null` (version 2, and ratings in every
  version) or a string that is empty or only spaces (text questions in versions 1 and 3)."
- **Override in the statement:** partly. It allows either form for any question ("the JSON `null`
  value, or a string that is empty or only spaces"), so learners aren't misled. The domain is the
  outlier.
- **Smallest fix:** loosen the domain to "either form, in any version". Expected outputs
  unchanged. While editing it, also say how `would_recommend` (v3, boolean) is skipped: the data
  uses `null`, which the current wording doesn't cover.
- **Row alternative (verified):** both rows → `""`, and drop `'null'` from line 49's pick (still
  one `rand()` call). All three expected outputs unchanged; traps unchanged.

### 18. 0087 Mandatory training still to do, test 08 (generated): employee 87 hired `2025-12-01`, left `2025-01-13`

- **Rule broken** (implied, HR): "`left_on` … is set only once someone has actually left". The
  generator draws `left_on` in 2025 regardless of `hired_on`.
- **Override in the statement:** none.
- **Smallest fix:** in the generator, if `left < hired`, set `left = hired`. No extra `rand()`
  call. Expected output unchanged: only `left_on IS NULL` matters, and no trap or alt reads
  `hired_on`.

### 19. 0061 Kill feed from the match log, test 04: row `(800401, 8, '[04:3')`

- **Rule broken** (gaming): "`match_log.line` starts with the match clock `[mm:ss]` and a space."
- **Override in the statement:** partly. "lines the logger cut off part-way", and the test's
  checks line says "inside … the clock" on purpose.
- **Smallest fix:** loosen the gaming wording, for example "Every complete line starts with …; a
  line the logger cut off can stop anywhere, even inside the clock." Expected output unchanged.

### 20. 0053 Nested gift bundle prices: item `list_price` below 2.50

- **Rows:** tests 01, 02, 06, 07, 08, 09, 10, 11 and 12. 22 item rows from 0.30 to 2.40, for example
  `Kraft label` 0.30 and `Gift tag` 0.45.
- **Rule broken** (e-commerce): "Money is `numeric(10,2)` in one currency; amounts range from 2.50
  to 900.00."
- **Override in the statement:** none.
- **Smallest fix:** loosen the wording. The range almost certainly means `orders.amount` ("the
  900.00 cap on retail order amounts", as the trade section puts it), so say "order amounts range
  from …" and let product and unit prices go lower. Changing the rows would change
  `contents_price`.

### 21. 0080 Tiered volume discount: `trade_lines.unit_price` below 2.50

- **Rows:** tests 01, 03, 07, 08 and 09. 22 lines from 0.85 to 2.47.
- **Rule broken:** the same as entry 20. The trade section lifts the 900.00 cap only for line
  totals.
- **Smallest fix:** the same domain wording as entry 20. Expected outputs unchanged.

### 22. Healthcare `scheduled` appointments dated before finished ones in the same test (implied)

- **Rows:**
  - 0028 test 11: 6004 `scheduled` at `2024-10-08 14:30`, before a completed visit on
    `2024-10-10`.
  - 0040 test 07: 5602 at `2025-01-15 09:30`, before 10:00 the same day.
  - 0070 test 05: 5403 at `2025-03-31 19:00`, before `2025-04-02`.
  - 0086 test 01, the sample: 5023 at `2025-03-25`, before `2025-03-31`.
  - 0100 test 03: 5207 at `2024-11-05 09:30`, before 15:00.
  - 0100 test 09: 5802 at `00:10`, before a completed 23:40 slot.
- **Rule broken:** "`appointments.status` is one of `scheduled` (still in the future), …". A
  completed or no-show visit later in the same data puts "now" after the scheduled one.
- **Override in the statement:** none. 0012 repeats "still in the future".
- **Smallest fix:** loosen healthcare, for example "`scheduled`: not yet marked; usually in the
  future, but a past slot can stay `scheduled` until the desk updates it." Expected outputs
  unchanged. Moving the rows would change 0040's busy blocks and 0100's clashes.

---

## Overridden by the statement (not clashes)

- **0035** tests 01, 02, 08 and 10: the same product on more than one line of an order. The
  statement says so ("An order can list the same product on more than one line"), and the schema
  leaves the primary key off, exactly as the e-commerce rule asks.
- **0021** test 09: an unmatched debit (`account_id` NULL). The statement names it ("including
  debits with no `account_id`"). It goes against the finance rule in entry 15, so if entries 15
  and 16 are fixed in the rows, this override stays as the one deliberate exception.

## Near-misses that don't count

- **0057** test 08: `mailbox.example` emails. The rule is "Email domains end in `.example`"; the
  bracketed list reads as examples.
- **0089** test 05: a shelf with `num` 10. The domain gives ranges only for warehouses (1 to 9) and
  aisles and bins (1 to 99).

## Checked, clean

Per domain, the problems with no clash, and what was checked across the whole domain.

- **e-commerce:** 0001, 0002, 0017, 0018, 0035, 0073, 0083, 0099, 0101.
  - Every order has a line (0035, 0101); a bundle's `list_price` NULL is allowed (0053).
  - Id floors; `status` and `payment_method` values; order amounts 2.50 to 900.00; category and
    kind values; years.
  - Bundle cycles; volume tiers don't overlap (0080); price periods don't overlap and every 0101
    line has exactly one price in force.
- **finance:** 0006, 0021 (override), 0037, 0067, 0071, 0081, 0091, 0103.
  - Id floors; direction and amount range; `merchant_category` values; cheques have six digits.
  - Email template and letter type values; each loan's first row; `monthly_payment` above the
    first month's interest.
- **gaming:** 0030, 0034, 0043, 0044, 0054, 0060, 0084, 0097, 0106.
  - `season_id` format and quarter dates; scores inside their season; points range.
  - At most one win per match, and no win or loss beside a draw; at most 4 players.
  - NULL `map_id` only in custom matches; a map in rotation; seeds; ratings 0 to 3,000;
    `device_id` format; years.
- **healthcare:** 0012, 0013, 0045, 0063, 0065.
  - Id floors; status values; email domains; item codes and shelves; lab codes and units (INR
    NULL, never `''`).
  - Stays don't overlap and are recorded to the minute; ward names; report period. No other
    off-hour or off-quarter starts.
- **hr:** 0004, 0005, 0024, 0032, 0050, 0072, 0079, 0102.
  - No `left_on` after 2025 anywhere; no applicant email with a space inside; email, phone and
    URL formats.
  - Department ids in tens; level values; salary range; manager links, no cycles, and a current
    employee's manager is current.
  - `salary_history` unique; holiday regions; review scores and years; exactly one of
    `employee_id` and `contractor_name`.
- **logistics:** 0010, 0011, 0039, 0042, 0056, 0059, 0068, 0089, 0104.
  - Depot and hub id ranges; service values; trunk hours; `parcels` JSON shape (weights 0.1 to 30
    with 2 decimals).
  - Scan and queue parcel ids; queue weights; storage-node kinds, parents, levels, numbers and no
    cycles.
  - Stock item codes, quantities and costs; stock never runs out (FIFO).
- **marketing:** 0014, 0029, 0046, 0047, 0057, 0058, 0076, 0094, 0105.
  - Id floors; channel and device values; daily caps 40 to 400; `landing_url` shape and parameter
    names.
  - Event types; signup sources; customer countries and VIP flags; suppression reasons; charges
    positive.
  - `clicks <= impressions`; touch channels; years 2024 to 2026.
- **product-analytics:** all 10 (0003, 0016, 0019, 0020, 0036, 0041, 0069, 0077, 0090, 0095).
  - Event types and platforms; `properties` keys in camelCase with known shapes; daily actives in
    range or NULL.
  - Feature names; release format and load times; every experiment has a `control` variant. The
    domain gives no year range.
- **social:** all 11 (0031, 0033, 0048, 0049, 0055, 0062, 0064, 0074, 0085, 0092, 0096).
  - Id floors; post kinds and account statuses; handles unique; reshares point to earlier posts;
    reaction keys and tallies.
  - Report reasons, and `resolved_at` not before `reported_at`; only the recipient replies to a
    DM.
  - Unique step names (also after trimming and lower-casing); phone numbers in the drama ranges
    with the allowed punctuation and prefixes.
- **streaming:** 0008, 0009, 0025, 0026, 0038, 0052, 0066, 0078, 0107.
  - Genre and device values; release years and runtimes; screen limits.
  - Charges equal plan prices and refunds mirror them; the first subscription's trial is at most
    30 days; plan changes are charged at once.
  - One subscription at a time; no two charges of one viewer share a `paid_at`; amounts are never
    0; histogram counts are at least 0.

## Scratch tools (not in the repo; the scratchpad is cleared on reboot)

- `/private/tmp/claude-501/s/927736525878/scratchpad/audit/dump.mts`: loads every test into
  PGlite and dumps the tables to `dump.json`.
- `/private/tmp/claude-501/s/927736525878/scratchpad/audit/check.mjs`: the per-domain rules.
- `/private/tmp/claude-501/s/927736525878/scratchpad/audit/whatif.mts`: takes edited copies of
  tests and reports changes in expected output, trap catches and alts.
- `/private/tmp/claude-501/s/927736525878/scratchpad/audit/edits/`: the edited copies used for
  the "verified" fixes.

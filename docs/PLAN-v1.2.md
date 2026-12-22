# Plan v1.2: nine more techniques

> Drafted 2026-12-22. **List approved by Yaksh 2026-12-22, unchanged. Built the same day.** Handoff log:
> `STATUS-v1.2.md`. Read only the current chunk. v1 and v1.1 are in `PLAN.md`; `PLAN-2.md` is the
> parked Phase 2 (domain, sign-in) and is unrelated.

**Goal:** add the analytics techniques the 112 problems don't teach yet, or teach only in halves.
Yaksh reopened content for this batch on 2026-12-22 (it was paused on 2026-12-10).

**Rules that matter most here** (CLAUDE.md non-negotiables 2 and 3): the technique is the only thing
taken from outside. Scenario, tables, wording, title, thresholds and data are our own. No company
names, no "asked at", and no source notes in the repo.

## Coverage check (2026-12-22, against statements and reference solutions)

**Already covered, nothing to add**

| Technique | Problems |
|---|---|
| Next-month cohort retention, retention triangle | 0020, 0052, 0084 |
| Sessions from an event stream | 0036, 0092 |
| Monthly totals with year-over-year change | 0017, 0081, 0082 |
| Rank and top N within a group | 0002, 0054, 0110 |
| Above the group's average | 0015, 0023 |
| Moving window per entity | 0021, 0108 |
| Gaps in sequences, consecutive runs | 0003, 0034, 0071, 0076 |
| Recursive CTEs | 0032, 0039, 0049, 0053, 0103, 0106 |

**Partial or missing**

| Technique | Today | New |
|---|---|---|
| Each entity's top category per period, then movement between periods | missing (0051 moves quartiles, not categories) | 0113 |
| Distinct users in a trailing window; who enters and who leaves it | missing (was a 10h candidate) | 0114 |
| Share of a trailing-window total | halves only: 0067 share, 0108 window | 0115 |
| Fewest groups that reach a share of the total | partial: 0068 stops *under* a cap | 0116 |
| First-time vs back after a break, in one report | halves only: 0083, 0044 | 0117 |
| Last N months against the N before | missing | 0118 |
| Growth ranking with a minimum base | partial: 0081 has growth, no ranking | 0119 |
| No matching row *or* a matching row with blanks | halves only: 0087, 0098 | 0120 |
| Several distinct values within one entity and period | partial: 0043 and 0048 have no period | 0121 |

## The batch (9 problems: 2 Easy / 6 Medium / 1 Hard)

| id | Diff | Domain | Working title | Technique and trap |
|---|---|---|---|---|
| 0113 | M | streaming | Where viewers' main genre moved | Top genre by minutes per viewer per quarter, then a from/to table. Viewers who stayed get a row; viewers who watched nothing in the second quarter go to `none` (an inner join loses them); stated tie rule |
| 0114 | H | product-analytics | Joining and leaving the 28-day active base | Per day: active users, entered, left. Activity before the report window counts; a user leaves on day 28 after their last event, not 27; someone can leave and re-enter; quiet days still show |
| 0115 | M | marketing | Each channel's share of trailing seven-day spend | Window total over window total. A channel with no spend today still has a share (needs a channel × day grid); the first days look back before the report starts; a zero total gives NULL |
| 0116 | M | logistics | The fewest depots behind 80% of parcels | Running share, largest first, per week. The depot that *crosses* 80% counts (`<= 80` drops it); exactly 80% stops there; equal volumes don't change the count |
| 0117 | M | healthcare | First visits and returns after a long break | Three groups per week from one LAG. History before the window decides "first"; several visits on one day collapse first; the exact boundary day |
| 0118 | M | finance | Customers whose card spend fell by a third | Last three full months against the three before, anchored on the data. A month with no spend is 0; no recent spend is −100% and must appear; no earlier spend is left out, not a division error |
| 0119 | M | social | The three fastest-growing communities | Year-over-year growth, then top three. Minimum base, so 1 → 5 doesn't win; no posts last year is not infinite growth; rank on the unrounded value |
| 0120 | E | hr | Timesheets with missing employee details | LEFT JOIN, then NULL checks: no employee row at all, or a row with a blank field. An inner join hides the first kind; blank strings count as missing |
| 0121 | E | gaming | Players who tried three modes in one day | GROUP BY player and day, HAVING COUNT(DISTINCT). COUNT(*) counts replays; grouping by player alone mixes days; a player who qualifies on two days is listed once per day |

After it: **121 problems, 38 Easy / 51 Medium / 32 Hard.** Six Medium in one batch leans the mix
that way; 0117 or 0118 could go to Hard with an extra rule if Yaksh wants it balanced.

## Chunks

### Chunk 22: Approve the list · ✅ DONE 2026-12-22 (all nine, no changes)

### Chunk 23: Write the batch · parallel writers
- **Lead first:** check each domain file has the tables needed; agree any new table before writers
  start (one owner per domain file).
- **Four writers at a time at most** (seven at once hit the 5-hour limit in 10h). Split: A = 0113 +
  0119, B = 0114 + 0121, C = 0115 + 0116, D = 0117 + 0118 + 0120. Domains don't overlap.
- Each works in its own `_w23-<name>/` scratch folder at the repo root, builds with `--problems`,
  runs its own `hunt:traps`, and never touches git.
- Every trap named in the table becomes a file in `traps/` that fails at least one test, and each
  problem has at least one alternative solution in `alt/`.
- **Done when:** nine problems pass the quality gates in `CONTENT.md`, each compiled test is under
  512 KB, and references run well under 1 s.

### Chunk 24: Merge and ship · lead
- Merge the folders into `problems/`, read every statement against `statement-style.md`, and place
  the problems in `_plans.yaml` (update the blurb counts).
- Add the nine techniques as rows in `docs/brainstorming/interview-patterns.md`.
- `build:problems`, `check`, unit, site build, e2e. Commit by explicit paths, one push.
- **Done when:** the push succeeds and STATUS is updated. Yaksh reviews while he solves.

## Not in this batch
- Query-efficiency grading. "Correct but wasteful" is a real skill, but it needs a design of its own
  (chunk 12d only flags slow answers). Raise it only if he asks.
- Other SQL dialects. The site is PostgreSQL only.

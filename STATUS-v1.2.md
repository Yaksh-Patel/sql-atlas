# Status: v1.2 (nine more techniques)

> Covers v1.2 only. `STATUS.md` stays the log for v1 and v1.1 and holds the lessons that still
> apply (CI, sandbox, content). Plan: `docs/PLAN-v1.2.md`.

## Start here (2026-12-22)

**All chunks done 2026-12-22. Waiting on Yaksh's review, at his own pace.** The site has 121 problems
(38 Easy / 51 Medium / 32 Hard).

| Chunk | What | State |
|---|---|---|
| 22 | Approve the nine problems | ✅ 2026-12-22, no changes |
| 23 | Write them, four writers in parallel | ✅ 2026-12-22 |
| 24 | Merge, study plans, checklist, ship | ✅ 2026-12-22 |

## Prompt for the next session

> Read STATUS.md and STATUS-v1.2.md. v1.2 is finished and content is paused again. Apply any notes I
> have on 0113–0121; propose nothing new unless I ask.

## Done

- **2026-12-22, chunks 23–24:** 0113–0121 written, merged and placed in the study plans (SQL basics 28,
  Dates and time 29, Interview warm-up 27, plus Window functions and The Hard set). Every trap fails a
  test; the trap hunt left no real hole. Judgment calls worth knowing:
  - 0113's `no-tie-break` trap is caught by test 10 only, through the plan Postgres picks at that size
    (as 0110's is). After a PGlite upgrade, rerun `--matrix` there first.
  - 0114: the base is 28 dates including the day itself; back exactly 28 days later means never left.
  - 0118: amounts at exactly a third are chosen so that ratio, percentage and average forms all pass.
  - 0119 reads a monthly roll-up (`community_monthly_posts`), so a 100-post minimum fits a short sample.
  - 0113, 0117 and 0118 run about 270 words against the 200 target, because every tested rule is stated.

- **2026-12-22:** coverage check of the 112 problems against a list of common analytics techniques.
  Eight technique groups were already covered; nine are partial or missing and became 0113–0121.

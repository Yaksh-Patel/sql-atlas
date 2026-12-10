---
id: 62
slug: healthy-moderation-record
title: Communities with a healthy moderation record
difficulty: hard
categories: [having, aggregation, nulls]
domain: social
ordered: true
hints:
  - Keep the quarter's reports with WHERE, group them by community, and decide all three rules in HAVING. Each rule is a count, a share or an "every report" check over the group.
  - "An open report has a NULL `resolved_at`, so anything computed from it is NULL. Count the quick reports with a condition that is true only for a resolved, quick report, and for the 72-hour rule give an open report the cut-off as its end time. `bool_and` and `MAX` skip NULLs, so a NULL there would let an open report off."
  - "HAVING COUNT(*) >= 5 AND COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') >= 0.9 * COUNT(*) AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00') <= r.reported_at + interval '72 hours')"
added: 2026-12-09
---

Lumenreed's trust and safety team is choosing which communities' volunteer moderators to thank
for the third quarter of 2025. They want communities whose members' reports were dealt with
quickly and where nothing was left waiting.

Each row of `reports` is a report a member filed about a post in `community_id`. `resolved_at`
is set when a moderator closes the report, and is NULL while it is still open. The data was
taken at the **cut-off, `2025-10-02 00:00:00`**: no timestamp in either table is later than that.

Only reports made **in the quarter** count: `reported_at` from `2025-07-01 00:00:00` up to but
not including `2025-10-01 00:00:00`. Reports made before or after that play no part, whatever
their state. For each community's quarter reports:

- A report was **handled within 24 hours** if it is resolved and `resolved_at` is at most 24
  hours after `reported_at`. Exactly 24 hours counts. A report still open at the cut-off was
  not handled within 24 hours.
- A report's **wait** is from `reported_at` to `resolved_at`, or, if it is still open, to the
  cut-off.

A community has a **healthy record** when all three of these hold:

1. it has **at least 5** quarter reports (communities with fewer are left out, however good
   their record);
2. **at least 90%** of its quarter reports were handled within 24 hours. Exactly 90% passes.
   Use the exact share, not the rounded percentage in the output;
3. **no** quarter report has a wait of more than 72 hours. Exactly 72 hours is fine.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `community_id` | the community |
| `name` | its name, from `communities` |
| `reports` | how many quarter reports it had (an integer) |
| `within_24h_pct` | 100 × the reports handled within 24 hours ÷ `reports`, a number rounded to 1 decimal place (for example `90.9`) |

Return one row per community with a healthy record. Order the rows by `within_24h_pct` as
returned (rounded), highest first, then by `community_id`.

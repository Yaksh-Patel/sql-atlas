---
id: 62
slug: healthy-moderation-record
title: Communities with a healthy moderation record
difficulty: hard
categories: [having, aggregation, nulls]
domain: social
ordered: true
hints:
  - "Keep the quarter's reports, group them by community, and test all three rules on each group. Each rule is a count, a share or an 'every report' check over the group."
  - "An open report has no `resolved_at`, so anything worked out from it is unknown (NULL). Count the quick reports with a test that is true only for a resolved, quick report, and for the 72-hour rule give an open report the cut-off as its end time: most aggregates skip NULLs, which would let an open report off. Dividing two whole-number counts drops the fraction."
  - "HAVING COUNT(*) >= 5 AND COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') >= 0.9 * COUNT(*) AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00') <= r.reported_at + interval '72 hours')"
added: 2026-12-09
---

Lumenreed's trust and safety team wants to thank the volunteer moderators of communities whose
members' reports were dealt with quickly in the third quarter of 2025, with nothing left waiting.

Each row of `reports` is a report about a post in one community. `resolved_at` is blank (NULL)
while the report is still open. The data was taken at the **cut-off**, 00:00 on 2 October 2025.

Only **quarter reports** count: those made from 00:00 on 1 July 2025 up to, but not including,
00:00 on 1 October 2025. Other reports play no part, whatever their state. A report was
**handled within 24 hours** if it is resolved at most 24 hours after it was made; exactly 24
hours counts, and a report still open doesn't. A report's **wait** runs from `reported_at` to
`resolved_at`, or to the cut-off if it is still open.

A community has a **healthy record** when all three of these hold:

1. it has at least 5 quarter reports;
2. at least 90% of them were handled within 24 hours, by the exact share (exactly 90% passes);
3. none of them waited more than 72 hours (exactly 72 hours is fine).

For example, a community with 10 quarter reports, 9 handled within 24 hours and one made at
06:00 on 29 September and still open (a 66-hour wait), is healthy at 90.0. Had that report been
made at 23:00 on 28 September (a 73-hour wait), it would not be.

| Column | Meaning |
|---|---|
| `community_id` | the community |
| `name` | its name, from `communities` |
| `reports` | how many quarter reports it had |
| `within_24h_pct` | the share of them handled within 24 hours, as a percentage rounded to 1 decimal place (10 of 11 is 90.9) |

One row per community with a healthy record. Order by `within_24h_pct` as returned (rounded),
highest first, then by `community_id`, lowest first.

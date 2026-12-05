## Approach

The average is a single number, so compute it in a scalar subquery and compare each campaign
against it. The 2025 condition has to appear in both places: once for the campaigns you list,
and once inside the subquery for the campaigns you average:

```sql
AND spend > (SELECT AVG(spend) FROM campaigns
             WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
```

`AVG` ignores NULLs, so unbilled campaigns are out of the average with no extra work, and
`NULL > anything` is never true, so they never appear in the result either. A half-open range
(`>= 1 January` and `< 1 January next year`) includes both ends of the year and keeps working
if the column is ever a timestamp; `BETWEEN '2025-01-01' AND '2025-12-31'` is also correct for a
`date`.

`AVG(spend) OVER ()` over the 2025 campaigns, filtered in an outer query, gives the same answer.

## Common mistakes

- **`>=` instead of `>`.** A campaign exactly at the average is not above it.
- **Averaging every campaign.** Without the year filter in the subquery, big campaigns from
  other years move the bar.
- **Filtering only the subquery.** The average is right, but campaigns from 2024 and 2026 that
  beat it are listed too.
- **`AVG(COALESCE(spend, 0))`.** An unbilled campaign did not cost 0; counting it as 0 lowers the
  average and lets cheaper campaigns through.
- **Strict year bounds.** `start_date > '2025-01-01' AND start_date < '2025-12-31'` drops the
  campaigns that started on the first and last day of the year.
- **`GROUP BY campaign_id HAVING spend > AVG(spend)`.** Each group holds one campaign, so its
  average is its own spend and nothing is ever above it. The comparison needs an average over
  all the 2025 campaigns, which a subquery or a window function gives.

## In an interview

Say which rows the average is over before you write it ("2025 campaigns with a spend, one value
per campaign"). If spend were stored as daily rows instead, the average per campaign and the
average per row would differ, and that is the follow-up an interviewer is likely to ask.

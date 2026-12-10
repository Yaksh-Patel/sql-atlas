## Approach

This is **gaps and islands** on calendar dates, but the dates have to be built first: the raw
table has one row per charge, several a day, and the cap is about the day's total.

1. Add the charges up per campaign per calendar date, `GROUP BY campaign_id, charged_at::date`.
   The cast puts a charge at `23:59:59` and one at `00:00:00` on their own dates.
2. Join the cap and keep the days with `day_spend > daily_cap`. A NULL cap makes the comparison
   NULL, so uncapped campaigns drop out without extra code.
3. Give every run of consecutive over-budget dates a shared key. Number each campaign's
   over-budget days 1, 2, 3… in date order and subtract that from the date:

```sql
spend_day - (ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day))::int AS run_key
```

   Along consecutive dates both the date and the number go up by one, so the difference stays
   put. When a date is missing from the list (under the cap, or no charges at all) the date jumps
   by two or more while the number still goes up by one, so the key changes and a new run starts.
4. Group by campaign and key: `MIN` and `MAX` of the date are the run's ends, `COUNT(*)` its
   length and `SUM(day_spend - daily_cap)` its overspend. `HAVING COUNT(*) >= 3` keeps the long
   enough runs.

Two other shapes work. `LAG(spend_day)` can flag each over-budget day that doesn't follow the
previous one by exactly one date, and a running `SUM` of the flags numbers the runs. Or build a
full calendar per campaign with `generate_series`, mark every date over or not (a date with no
charges is not), and use the difference of two `ROW_NUMBER`s; that one needs the calendar,
because without it a missing date is invisible.

## Common mistakes

- **Comparing single charges with the cap.** `WHERE amount > daily_cap` on `ad_charges` finds
  only the days with one big charge. A day that goes over through three charges of 40 against a
  cap of 100 is never flagged.
- **Numbering charges instead of days.** If the day's total comes from a window `SUM` and the
  rows stay one per charge, `ROW_NUMBER` counts two or three per date, the date-minus-number key
  shifts within a day, and runs fall apart. Collapse to one row per day before numbering.
- **Consecutive rows instead of consecutive dates.** The two-`ROW_NUMBER` trick over the days
  that have charges finds runs of adjacent *rows*. A date with no charges isn't a row, so it
  doesn't break anything and two runs either side of it merge.
- **`>=` the cap.** Spending exactly the cap is within budget; `>=` turns those days into
  over-budget ones and stretches runs.
- **`HAVING COUNT(*) >= 2`** (or `> 3`). Three days running means at least three.
- **Day of the month instead of the date.** `EXTRACT(DAY FROM spend_day) - ROW_NUMBER()` works
  until a run crosses a month end: 30 April is day 30, 1 May is day 1, and the run splits. Date
  arithmetic (`date - integer`) knows the calendar.

## In an interview

Say out loud what makes two days "consecutive" here: calendar adjacency, not adjacent rows. Then
check the grain before reaching for the island trick, which needs exactly one row per date. Being
asked about a day with no data at all is a common follow-up; the answer is that it simply has no
row, so only date arithmetic (or a generated calendar) can notice it.

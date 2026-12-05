## Approach

Keep the seven dates, turn each timestamp into its date, and count distinct users per date and
platform. The window is a half-open range on the timestamp: from midnight on the first day up
to, but not including, midnight on the day after the last.

```sql
WHERE occurred_at >= '2024-06-10' AND occurred_at < '2024-06-17'
```

`COUNT(DISTINCT user_id)` does the deduplication: a user with many events on one platform that
day counts once, and a user on two platforms counts once in each group, because each platform
is its own group.

Filtering on the date instead (`occurred_at::date BETWEEN '2024-06-10' AND '2024-06-16'`) is also
correct, since both ends of a date `BETWEEN` are whole days.

## Common mistakes

- **`COUNT(*)`.** That counts events. Daily active users counts people.
- **Deduplicating per user and date only.** Keeping one row per user per day (say their first
  event) before grouping by platform drops their other platforms that day.
- **`BETWEEN '2024-06-10' AND '2024-06-16'` on the timestamp.** `'2024-06-16'` becomes midnight,
  so everything after 00:00 on the last day is lost.
- **`BETWEEN '2024-06-10' AND '2024-06-17'`.** Closer, but `BETWEEN` includes its upper end, so an
  event at exactly midnight on 17 June adds an eighth day.
- **Grouping by `occurred_at`.** The output shows a date, but the groups are event timestamps, so
  one day splits into many rows.
- **Sorting by platform first.** The statement asks for date, then platform.

## In an interview

Say which time zone "a day" is in. Here it is UTC; a real DAU chart is often in the company's
or the user's local time, which moves late-evening events to another date. Also mention that
daily platform counts can't be summed into a daily total: a user on two platforms would be
counted twice.

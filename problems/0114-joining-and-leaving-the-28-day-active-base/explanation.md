## Approach

Each active date keeps a user in the base for 28 days: that date and the 27 after it. While the next
active date arrives in time, the user stays in; when it doesn't, they leave. So a user's history is
a series of **stays**, and finding them is a gaps-and-islands problem with a tolerance of 28 days.

Take one row per user and active date, over **all** the history, and mark where a stay starts:

```sql
CASE WHEN active_on - LAG(active_on) OVER w <= 28 THEN 0 ELSE 1 END AS starts_stay
```

A user's first active date has no previous one, so the comparison is NULL and falls to the `ELSE`.
A running sum of `starts_stay` numbers each user's stays, and each stay needs only two dates:

```sql
MIN(active_on)      AS joined_on,
MAX(active_on) + 28 AS left_on
```

The numbers are easy to get wrong, so check them on one user. Last active on 10 April, they are in
the base on 10 April + 27 = 7 May, and the first day out is 10 April + 28 = 8 May. If they are active
again on 8 May itself, a gap of 28, that day's window contains 8 May and they never left. A gap of 29
leaves exactly one day outside.

Finally, start from a calendar of the 31 days and left join the stays that touch each day. The three
counts are filters on the same rows: `left_on > day` is in the base, `joined_on = day` joined,
`left_on = day` left. `COUNT` gives 0 on a day that matches no stay.

Two other ways to get there: list the base on every day from 30 April and full join each day to the
day before, which follows the definitions word for word but builds a row per user per day; or turn
joins and leaves into +1 and -1 and take a running total. Postgres can also merge the 28-day ranges
itself with `range_agg`.

## Common mistakes

- **Leaving a day early.** `MAX(active_on) + 27` is the last day **in** the base, not the first day
  out.
- **A window of 29 days.** `BETWEEN day - 28 AND day` includes both ends. Twenty-eight dates ending
  today start at `day - 27`.
- **Splitting at a gap of 28.** A user back on the very day they would have left was in the base the
  day before and is in it today, so nothing happened.
- **Starting the history on 1 May.** Everyone active in April then seems to join in May. Looking back
  27 days is not enough either: 1 May is compared with 30 April, whose window reaches back to 3 April.
- **One stay per user.** The first and last event ever hide every break in between. Counting only
  first events as joins misses the people who come back.
- **Reading the moves off the total.** If one user joins and another leaves, the total doesn't change
  and both moves disappear.
- **Forgetting the last stay.** `LEAD` is NULL after a user's last event, and `NULL > 28` is not true,
  so the users who never return are never counted as leaving.
- **Timestamps instead of dates.** 08:15 to 21:40 twenty-eight dates later is more than 28 days of
  hours, but no day was missed.
- **Losing quiet days.** Grouping the events, or an inner join to the stays, drops days with nothing
  to count.

## In an interview

Agree on the window's edges before writing anything: "28 days including today?" decides both numbers.
Then offer the check that ties the columns together: yesterday's base plus today's joins minus
today's leaves must equal today's base. It catches missed returns and leavers who are never counted.
It can't catch a wrong window length, or a join and a leave that cancel out, so also work one user
through by hand, with gaps of 28 and 29 days.

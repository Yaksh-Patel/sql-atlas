## Approach

1. **Pin the dates to the data.** One row holds the start of the month of the latest transaction:

```sql
date_trunc('month', MAX(posted_at)) AS this_month
```

That month is left out. The recent period starts three months before `this_month` and the earlier one
six months before. Both end just before the next one starts, so `>=` the start and `<` the end put
every timestamp in exactly one period.

2. **One row per customer, two totals.** Read the six months once, join to `accounts` to reach the
   customer, and split the sum in two:

```sql
COALESCE(SUM(t.amount) FILTER (WHERE t.posted_at >= b.this_month - INTERVAL '3 months'), 0) AS recent
```

Because both periods are read together, a customer with purchases only in the earlier one still has a
row. Their recent `SUM` has no rows to add and gives NULL, and `COALESCE` makes it the 0 it means.

3. **Compare without dividing.** "No more than two-thirds" is `recent * 3 <= earlier * 2`: exact, with
   no rounding at the boundary. `earlier > 0` leaves out customers with nothing to fall from, so the
   percentage never divides by zero.

## Common mistakes

- **Joining two period totals with an inner join.** The customers who stopped completely have no recent
  row, so the join drops the very people the team most wants to call.
- **Averaging only the months with purchases.** `AVG` over monthly totals skips a month with no row.
  Spending 600.00 in one month of three is 200.00 a month, not 600.00.
- **Counting the unfinished month.** Nine days of September against a full month always looks like a
  fall.
- **Using today's date.** The report then changes with the day it is run, and on older data it is empty.
- **Taking the latest card purchase as the anchor**, or each customer's own latest row. The bank has
  one calendar for everyone; a customer who stopped in May would otherwise be compared on months that
  end in May.
- **Comparing rounded percentages.** A fall of 33.33% rounds to -33.3, the same as a third, but it may
  be a little short of one.
- **Subtracting refunds, or counting every debit.** Rent and transfers have no `merchant_category`, and
  the brief says refunds don't reduce spend.
- **Working per account.** A customer who switches from one of our cards to another hasn't left.

## In an interview

Ask what "last three months" means before writing anything: full calendar months or a rolling 90 days,
and measured from when. Then raise the two empty cases yourself. No recent spend is a fall of 100% and
belongs in the list; no earlier spend has no percentage at all.

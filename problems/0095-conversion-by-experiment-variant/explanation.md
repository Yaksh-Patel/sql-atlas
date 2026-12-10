## Approach

The unit of an A/B test is the user, but `experiment_exposures` has one row per time a page was
shown. So the first step is one row per user in the experiment, which also settles the
mixed users and the start time in one go:

```sql
GROUP BY user_id
HAVING COUNT(DISTINCT variant) = 1
```

A user seen only in one variant has one distinct variant; a user seen in both has two and is
dropped. With only one variant left in each group, `MIN(variant)` simply reads it, and
`MIN(exposed_at)` is the moment the user first saw the experiment.

Then ask, once per user, whether a purchase came at or after that moment:

```sql
EXISTS (… WHERE e.event_type = 'upgrade_purchase' AND e.occurred_at >= a.first_exposed_at)
```

`EXISTS` is a yes or no, so a user who bought three times converts once. Count the users and
the yeses per variant, and multiply by `100.0` before dividing so the division is not done in
integers.

Two other routes work as well. A `NOT EXISTS` can rule out a user with an exposure to a different
variant of the same experiment, with a `LEFT JOIN` to the purchases and `COUNT(DISTINCT …)` on
both sides. Or compare each user's first exposure with their latest purchase: if the latest is
not before the first exposure, at least one purchase counts.

## Common mistakes

- **Counting exposure rows.** `COUNT(*)` over `experiment_exposures` counts page views: a user
  who opened the page five times is five users, and keen users (who are also the likely buyers)
  are counted most.
- **Keeping the users who saw both pages.** Grouping by user and variant counts them in both
  variants. Taking the variant they saw first (`DISTINCT ON`) counts them in one. Either way,
  someone who saw the yearly price after the old page is counted as if they had a clean
  experience. The statement says to leave them out.
- **Any purchase, ever.** A user who was already paying before the experiment started was not
  converted by either page. Only purchases at or after the first exposure count.
- **Counting purchase rows.** A `LEFT JOIN` to the purchases gives one row per purchase, so
  `COUNT(e.event_id)` counts a user who upgraded twice as two conversions, and a variant can go
  over 100%. Use `EXISTS` or `COUNT(DISTINCT e.user_id)`.
- **Integer division.** `100 * converted / users` is computed in integers, so 2 out of 3 gives
  `66`, not `66.7`.

## In an interview

Say what you do with users who saw both variants before you write the query: leaving them out
is the usual call, but say how many there are. If there are a lot, the split itself is broken,
and the readout is not worth reading until that is fixed. It is also worth checking that the
two variants have about the same number of users (a "sample ratio" check) for the same reason.

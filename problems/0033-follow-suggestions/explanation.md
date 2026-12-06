## Approach

Four steps, each in its own CTE.

1. **Clean the follows.** `SELECT DISTINCT follower_id, followee_id … WHERE follower_id <> followee_id`
   leaves one row per real follow. Everything after this works on the clean set.
2. **Go two steps out.** Join the clean set to itself: the user follows someone, and that
   person follows a candidate.

   ```sql
   FROM real_follows me
   JOIN real_follows theirs ON theirs.follower_id = me.followee_id
   ```

3. **Drop what can't be suggested, then count.** Remove the user themself
   (`theirs.followee_id <> me.follower_id`) and anyone they already follow, with an anti-join
   back to the clean set. Group by user and candidate, count the distinct middle people, and keep
   counts of at least 2:

   ```sql
   AND NOT EXISTS (SELECT 1 FROM real_follows already
                   WHERE already.follower_id = me.follower_id
                     AND already.followee_id = theirs.followee_id)
   ```

4. **Cut to three.** Number each user's candidates with `ROW_NUMBER()`, ordered by count
   descending and then `suggested_id`, and keep numbers 1 to 3. `ROW_NUMBER` never gives two
   rows the same number, so the cut is always exactly three, and the `suggested_id` tie-breaker
   decides which tied candidates make it.

Order matters between steps 3 and 4: the exclusions happen *before* the top-three cut, so a user
who follows the most popular accounts still gets three real suggestions.

Once the follows are clean, `COUNT(*)` and `COUNT(DISTINCT me.followee_id)` give the same answer,
because each (user, middle person, candidate) path appears once. The `DISTINCT` is a cheap
guard if someone later points the query at the raw table.

## Common mistakes

- **Counting rows on the raw table.** With `COUNT(*)`, a follow logged twice counts twice, on
  either step. An account followed by only one of the people you follow can reach 2 and be
  suggested, or jump ahead of a real 2.
- **Not removing accounts already followed.** The people you follow often follow each other,
  so they come back as top suggestions.
- **Suggesting the user to themself.** If two of the people you follow follow you back, you are
  two steps away from yourself with a count of 2. Removing self-follow rows doesn't fix this;
  you need `suggested_id <> user_id` as its own condition.
- **`RANK()` instead of `ROW_NUMBER()`.** Tied counts share a rank, so a tie at third place
  keeps four or more suggestions, and the numbers repeat (1, 2, 2, 2).
- **Cutting to three before excluding.** Ranking every two-step account and then deleting the
  already-followed ones leaves gaps: a user whose top candidates are people they already follow
  ends up with one suggestion when three were available.
- **Breaking ties by the higher id.** The statement asks for the lower `suggested_id` first.

## In an interview

Say out loud where each filter goes relative to the top-N cut: exclusions and the minimum count
belong before ranking, because they decide who is eligible, not who wins. Then mention cost:
the two-step join grows with the square of a popular account's follower count, so in production
this runs as a batch job, often with a cap on how many people a single middle account can
contribute.

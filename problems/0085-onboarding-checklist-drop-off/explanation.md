## Approach

The rows of the answer are the steps of the checklist, so the query starts from
`onboarding_steps`, not from the events. The events only supply the counts, and a step with no
matching events still needs its row, which is what a `LEFT JOIN` gives:

```sql
LEFT JOIN checklist_events e
       ON e.step_no = s.step_no
      AND e.action = 'completed'
```

The `completed` test sits in the `ON` clause on purpose. There it decides which events attach
to a step; a step left with none keeps one row of NULLs. Then count members, not events:

```sql
COUNT(DISTINCT e.user_id) AS members
```

`DISTINCT` turns a member's repeat completions into one. On a step with only the NULL row,
`COUNT` skips the NULL and returns `0`, so no `COALESCE` is needed. Events for retired steps
never match a row of `onboarding_steps`, so they drop out by themselves.

`COUNT(DISTINCT …) FILTER (WHERE e.action = 'completed')` over a plain `LEFT JOIN` is an equally
good way to ignore the dismissals, and so is counting per step first and joining the counts to
the checklist with `COALESCE(members, 0)`.

## Common mistakes

- **An inner join, or starting from the events.** Either way the steps come from the events, so
  a step nobody completed is missing instead of showing `0`. Starting from the events also brings
  back the retired steps, with a NULL name.
- **`WHERE e.action = 'completed'` after the `LEFT JOIN`.** The row the `LEFT JOIN` kept for an
  empty step has `action` NULL, and `WHERE` throws it away, so the join is an inner join again.
  Conditions on the right-hand table of a `LEFT JOIN` belong in `ON` (or in a `FILTER`).
- **Forgetting `action`.** A member who tapped "not for me" didn't complete the step.
- **`COUNT(e.user_id)` or `COUNT(*)`.** These count events: a member who joined three
  communities counts three times for "Join a community". `COUNT(*)` also counts the NULL row, so
  an empty step shows `1`.
- **Ordering by name.** The checklist order is `step_no`; alphabetical names put the steps in a
  meaningless order.

## In an interview

Say first where the rows come from: "one row per step, so I start from the steps table". That
one sentence rules out the inner join and the `WHERE` filter. Then mention that this counts each
step on its own; a strict funnel, where a member only counts for step 3 after completing 1 and
2, would be a different (and smaller) set of numbers.

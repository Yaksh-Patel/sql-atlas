## Approach

Think of it as two lists: the pairs that **should** exist (every current employee with every
mandatory course) and the pairs that **do** exist (the completions). The answer is the first
list minus the second.

1. Build the "should" list by pairing each current employee with each mandatory course:
   `employees CROSS JOIN courses`, with `c.mandatory` and `e.left_on IS NULL`.
2. Keep a pair only if no completion matches it on **both** keys:

```sql
AND NOT EXISTS (SELECT 1 FROM training_completions t
                WHERE t.employee_id = e.employee_id AND t.course_code = c.course_code)
```

`NOT EXISTS` only asks whether a matching row is there, so a course done twice is no different
from a course done once, and the contractors' rows (NULL `employee_id`) never equal anyone and
never match. A `LEFT JOIN` on both keys with `WHERE t.completion_id IS NULL` works too, and so
does `EXCEPT` of the two pair lists.

## Common mistakes

- **`NOT IN` against a list with a NULL in it.** `e.employee_id NOT IN (SELECT employee_id …
  WHERE course_code = c.course_code)` looks fine, but once a contractor has completed that
  course the list holds a NULL, and `22 NOT IN (21, NULL)` is unknown rather than true. Every
  row for that course quietly disappears. Add `WHERE employee_id IS NOT NULL` to the subquery,
  or use `NOT EXISTS`.
- **Matching on the employee only.** A subquery that checks `t.employee_id = e.employee_id` but
  not the course treats "has finished something" as "has finished this". Someone with three
  optional courses and no mandatory ones drops off the list entirely.
- **Comparing with `<>`.** Joining completions with `c.course_code <> t.course_code` finds
  courses the person has *another* completion for, which is not the same as having no
  completion for this one: anyone with two different completions owes everything, and anyone
  with none is never listed.
- **Forgetting the mandatory flag or the leavers.** Optional courses aren't owed, and people
  with a `left_on` date owe nothing.

## In an interview

Say the shape out loud: "required pairs minus actual pairs". It covers every "who hasn't done
X yet" question, and it makes clear the anti-join has to match on the whole pair. Then reach for
`NOT EXISTS` and mention why: the NULL rows that make `NOT IN` return nothing are common in real
tables (unmatched, external or not-yet-linked records).

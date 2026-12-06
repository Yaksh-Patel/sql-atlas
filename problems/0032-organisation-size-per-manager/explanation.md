## Approach

How far down an organisation goes isn't known in advance, so a fixed number of self-joins can't
reach everyone. A **recursive CTE** can: it keeps joining `employees` to the rows it found in
the previous round until a round finds nobody new.

Each row of the recursion is a pair (manager it started from, someone beneath them) plus how many
levels down that person is. The anchor is every current employee's link to their own manager, at
level 1:

```sql
SELECT manager_id AS root_id, employee_id AS member_id, 1 AS depth
FROM employees WHERE left_on IS NULL AND manager_id IS NOT NULL
```

The recursive step finds the current reports of each `member_id`, keeps the same `root_id` and
adds one to `depth`. Because the anchor starts a walk under every manager at once, each
(manager, person beneath) pair turns up exactly once: there is only one chain of command between
two people in a tree. Grouping by `root_id` then gives everything in one pass:
`COUNT(*) FILTER (WHERE depth = 1)` for direct reports, `COUNT(*)` for the whole organisation and
`MAX(depth)` for the levels. Only people with at least one current report ever appear as a
`root_id`, so the "who is a manager" rule comes for free.

The recursion ends because the data has no cycles: every walk runs out at people with no reports.
Leavers are filtered in both parts of the CTE; since a current employee never reports to a
leaver, no current person is lost by not walking through leavers.

Walking **upwards** works too: pair each current employee with their manager at distance 1, step
to that manager's manager with distance + 1, and group by the ancestor.

## Common mistakes

- **Two self-joins instead of recursion.** Joining reports, then reports of reports, sees two
  levels and stops. In a deeper organisation the total is too small and the levels stop at 2.
- **Counting the manager.** Starting each walk at the manager themself (level 0) is fine, but
  that starting row then has to be left out of the count, or every total is one too many.
- **Numbering from zero.** If direct reports are level 0, `MAX(depth)` is one short: a manager
  whose team all report directly shows 0 levels instead of 1.
- **Leavers in the walk.** Checking that the manager still works here isn't enough. Leavers
  keep their `manager_id`, so an unfiltered walk counts them, follows chains of leavers below
  them, and reports levels that no longer exist.
- **Joining direct reports to the walk.** Getting direct reports from a self-join and the
  organisation from the CTE in the same `FROM` repeats each organisation row once per direct
  report. `COUNT(DISTINCT …)` hides the fan-out on one count but not on the other.
- **Anyone named as a manager.** Taking managers from every `manager_id` value includes current
  employees whose reports have all left: they show up with zeros, but they manage nobody.

## In an interview

Say how the recursion stops before writing it. Here the statement guarantees there are no cycles;
with real HR data you would guard against a bad record that makes two people each other's
manager, for example by carrying the path walked so far in an array and refusing to revisit an
id (`WHERE NOT e.employee_id = ANY(path)`), or with Postgres's `CYCLE` clause.

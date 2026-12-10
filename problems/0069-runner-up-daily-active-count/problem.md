---
id: 69
slug: runner-up-daily-active-count
title: The runner-up daily active count
difficulty: easy
categories: [subqueries, nulls, ranking]
domain: product-analytics
ordered: false
hints:
  - The runner-up is the largest count that is smaller than the top count. You can find the top count with a subquery.
  - The answer must be one row even when there is no runner-up. An aggregate such as MAX with no GROUP BY always returns exactly one row, and gives NULL when it has nothing to look at; LIMIT/OFFSET or a rank filter on its own can return no rows.
  - "Keep only the days below the top, WHERE active_users < (SELECT MAX(active_users) FROM daily_actives), and take the MAX of what is left."
added: 2026-12-10
---

Fieldnote's growth dashboard has a "best day" tile showing the highest daily active user count
so far. The team wants a second tile next to it: the **runner-up**, the second-highest count.

`daily_actives` is a rollup with one row per UTC date: `active_users` is the number of distinct
users active that day. The rollup for a date runs after the date ends, so today's row (and any
date whose rollup failed) has `active_users` NULL. Leave those dates out: a NULL is not a count.

The runner-up is the second-highest **distinct** count. If the top count happened on several
days, those days all count as the top, and the runner-up is the next count below it: with counts
5812, 5812 and 5640, the runner-up is 5640.

**Output columns**:

| Column | Meaning |
|---|---|
| `runner_up_dau` | the runner-up count (an integer), or NULL if there isn't one |

Return **exactly one row**, always. When there is no runner-up (the table is empty, it has only
one counted date, or every counted date has the same count), return that one row with
`runner_up_dau` NULL, not an empty result.

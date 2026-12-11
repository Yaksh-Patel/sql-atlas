---
id: 69
slug: runner-up-daily-active-count
title: The runner-up daily active count
difficulty: easy
categories: [subqueries, nulls, ranking]
domain: product-analytics
ordered: false
hints:
  - "The runner-up is the largest count that is smaller than the top count. You can find the top count with a subquery."
  - "The answer must be one row even when there is no runner-up. An aggregate over the whole table, with no grouping, always returns exactly one row, and gives NULL when it has nothing to look at; skipping rows or filtering on a rank can return no rows at all."
  - "Keep only the days below the top, WHERE active_users < (SELECT MAX(active_users) FROM daily_actives), and take the MAX of what is left."
added: 2026-12-10
---

Fieldnote's growth dashboard has a "best day" tile showing the highest daily active user count so
far. The team wants a second tile next to it: the **runner-up**, the second-highest count.

`daily_actives` has one row per date. A date whose count hasn't been worked out yet (today, or a
failed rollup) has `active_users` blank (NULL); leave those dates out.

The runner-up is the second-highest **distinct** count: if the top count happened on several
days, they all count as the top, and the runner-up is the next count below it. For example, with
counts 820, 820, 760 and 700, the runner-up is 760.

| Column | Meaning |
|---|---|
| `runner_up_dau` | the runner-up count; blank (NULL) when there isn't one |

Exactly one row, always. When there is no runner-up (no counted dates, only one, or every counted
date has the same count), that row has `runner_up_dau` blank (NULL); the result is never empty.

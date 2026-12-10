---
id: 85
slug: onboarding-checklist-drop-off
title: Onboarding checklist drop-off
difficulty: easy
categories: [funnels, joins, aggregation]
domain: social
ordered: true
hints:
  - Every step on the checklist needs a row, even one nobody completed, so start from `onboarding_steps` and attach the events with a `LEFT JOIN`.
  - Count members, not events, and only `completed` events. If the `completed` test goes in `WHERE`, the steps with no completions lose their only row before the count.
  - "LEFT JOIN checklist_events e ON e.step_no = s.step_no AND e.action = 'completed', then COUNT(DISTINCT e.user_id) AS members"
added: 2026-12-10
---

New Lumenreed members see a **getting-started checklist**: add a profile photo, pick some
hobbies, join a community and so on. The growth team wants to see where people drop off: for
each item on the checklist, how many members have completed it.

- `onboarding_steps` has one row per item on the checklist as it is today, numbered in the order
  the app shows them (`step_no` 1, 2, 3, …).
- `checklist_events` has one row per thing a member did with an item: `action` is `completed`
  when they did it, or `dismissed` when they hid the item with "not for me" (always lower case).
  Members can do the items in any order. They can complete an item more than once (changing
  their photo again, joining a second community), and every time logs a new `completed` event.
  A member who dismissed an item can still complete it later, and the other way round.
- Items have been taken off the checklist over time. Their old events are still in
  `checklist_events`, with a `step_no` that is no longer in `onboarding_steps`; leave those
  events out.

A member **completed** a step if they have at least one `completed` event for it, whatever else
they did with it, and whether or not they completed the steps before it. Each member counts at
most once per step.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `step_no` | the step's number from `onboarding_steps` |
| `step_name` | the step's name from `onboarding_steps` |
| `members` | the number of different members who completed the step (an integer) |

Return **one row for every step in `onboarding_steps`**, including a step that nobody completed,
which shows `0` (not NULL). Order the rows by the checklist order (`ORDER BY step_no`).

---
id: 85
slug: onboarding-checklist-drop-off
title: Onboarding checklist drop-off
difficulty: easy
categories: [funnels, joins, aggregation]
domain: social
ordered: true
hints:
  - Every step on the checklist needs a row, even one nobody completed, so start from `onboarding_steps` and attach the events to it in a way that keeps steps with no events.
  - Count members, not events, and only `completed` events. If the `completed` test filters the joined rows afterwards, the steps with no completions lose their only row before the count; make it part of the join condition instead.
  - "LEFT JOIN checklist_events e ON e.step_no = s.step_no AND e.action = 'completed', then COUNT(DISTINCT e.user_id) AS members"
added: 2026-12-10
---

New Lumenreed members see a **getting-started checklist** (add a profile photo, pick some
hobbies, join a community). To see where people drop off, the growth team wants to know how many
members have completed each item.

`onboarding_steps` is the checklist as it is today, numbered in the order the app shows it. In
`checklist_events`, `action` is `completed` or `dismissed` (the member hid the item). Members can
do items in any order, complete an item many times, and dismiss it before or after completing it.
Events whose `step_no` is no longer in `onboarding_steps` belong to retired items and are left
out.

A member **completed** a step if they have at least one `completed` event for it, whatever else
they did with it and whether or not they did the steps before it. For example, a member who
dismissed step 2 and later completed it twice counts once for step 2; a member who only
dismissed it doesn't count.

Count, for each step on the checklist, the members who completed it.

| Column | Meaning |
|---|---|
| `step_no` | the step's number |
| `step_name` | its name |
| `members` | the number of different members who completed it; 0 if none |

One row for every step in `onboarding_steps`. Order by `step_no`, lowest first.

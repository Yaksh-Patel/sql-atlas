---
id: 96
slug: members-who-went-quiet-in-november
title: Members who went quiet in November
difficulty: easy
categories: [anti-joins, joins, dates]
domain: social
ordered: true
hints:
  - 'Two questions per member: did they post in October 2025, and did they post in November 2025? The first is an ordinary join; the second is a "has no matching row" question, an anti-join.'
  - "With a LEFT JOIN, the November test has to go in the ON clause. In WHERE, it runs after the join, on the NULL row that marks a member with no November post, and throws that row away: nobody is left. Use half-open ranges (`>= '2025-11-01' AND < '2025-12-01'`) so the last day counts in full."
  - "LEFT JOIN posts n ON n.user_id = u.user_id AND n.posted_at >= '2025-11-01' AND n.posted_at < '2025-12-01' … WHERE n.post_id IS NULL"
added: 2026-12-10
---

Lumenreed's community team sends a friendly "we miss you" note to members who were posting and
then stopped. This time they want the members who **posted in October 2025** but **posted
nothing in November 2025**.

- `users` has one row per account. `account_status` is `active` or `deactivated` (lower case).
  The note goes by email, so **leave out deactivated accounts**.
- `posts` has one row per post or reply, with its author (`user_id`) and when it went up
  (`posted_at`, a UTC timestamp with a time of day). Replies count as posting, like any other
  row. Posts go back to 2023, and there are posts from December 2025 too.

A member **posted in October** if they have at least one post from `2025-10-01 00:00:00` up to
but not including `2025-11-01 00:00:00`, and **posted in November** if they have at least one
from `2025-11-01 00:00:00` up to but not including `2025-12-01 00:00:00`. Only those two months
of 2025 matter: posts from other months, or from October and November of other years, neither
qualify nor rule a member out. A member who came back in December still went quiet in November.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `user_id` | the member's id |
| `handle` | the member's handle |
| `october_posts` | how many posts they made in October 2025 (an integer) |

Return one row per active member who posted in October 2025 and not in November 2025. Order the
rows by `october_posts` descending, then `user_id` ascending
(`ORDER BY october_posts DESC, user_id`).

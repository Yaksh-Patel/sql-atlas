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
  - If you attach the November posts with a join that keeps unmatched members, the November date test has to be part of the join condition. Tested afterwards, it runs on the empty row that marks a member with no November post and throws it away, so nobody is left. Use half-open ranges so each month's last day counts in full.
  - "LEFT JOIN posts n ON n.user_id = u.user_id AND n.posted_at >= '2025-11-01' AND n.posted_at < '2025-12-01' … WHERE n.post_id IS NULL"
added: 2026-12-10
---

Lumenreed's community team sends a friendly "we miss you" note to members who were posting and
then stopped. This time they want the members who **posted in October 2025** but **posted
nothing in November 2025**.

- The note goes by email, so leave out accounts whose `account_status` is `deactivated`.
- Each row of `posts` is a post or a reply, and both count as posting. Posts go back to 2023.

October runs from 00:00 on 1 October 2025 up to, but not including, 00:00 on 1 November 2025;
November from 00:00 on 1 November up to, but not including, 00:00 on 1 December 2025. Posts at
other times, including October and November of other years, neither qualify a member nor rule one
out. For example, a member who posted at 21:15 on 31 October 2025, in November 2024 and again in
December 2025 went quiet in November, with 1 October post.

| Column | Meaning |
|---|---|
| `user_id` | the member's id |
| `handle` | the member's handle |
| `october_posts` | how many posts they made in October 2025 |

One row per active member who posted in October 2025 and not in November 2025. Order by
`october_posts`, most first, then by `user_id`.

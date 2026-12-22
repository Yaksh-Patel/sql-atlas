---
id: 119
slug: three-fastest-growing-communities
title: The three fastest-growing communities
difficulty: medium
categories: [aggregation, pivoting, ranking, dates]
domain: social
ordered: true
hints:
  - "Get to one row per community first, holding two numbers: its posts in 2024 and its posts in 2025. Everything else in the question is about that row."
  - "Decide who may take part before you place anyone: enough posts in 2024, and more in 2025. Then place the communities on their exact growth, with the two tie rules after it, and round only the number you show."
  - "SUM(posts) FILTER (WHERE month >= '2025-01-01') gives one year's total. Then ROW_NUMBER() OVER (ORDER BY 1.0 * posts_2025 / posts_2024 DESC, posts_2025 DESC, community_id) AS place."
added: 2026-12-22
---

Lumenreed features its three fastest-growing communities on the home page each January. Very small
communities are left out, because a handful of extra posts would look like enormous growth.

`community_monthly_posts` has each community's number of posts per calendar month, from 2023 to
2025. A month with no posts has no row.

A community's **growth** is how much its total posts for 2025 rose over its total for 2024, as a
percentage of the 2024 total. For example, 400 posts in 2024 and 540 in 2025 is growth of 35.0. A
community takes part only if it had at least 100 posts in 2024 and more posts in 2025 than in 2024.

Place the communities by growth, highest first, comparing the exact values before any rounding.
Equal growth goes to the community with more posts in 2025, and if those are equal too, to the lower
`community_id`, so no two share a place. Return places 1 to 3.

| Column | Meaning |
|---|---|
| `place` | 1, 2 or 3 |
| `community_id` | the community |
| `name` | its name |
| `posts_2024` | its total posts in 2024 |
| `posts_2025` | its total posts in 2025 |
| `growth_pct` | its growth, rounded to 1 decimal place |

Up to three rows; fewer when fewer communities take part. Order by `place`.

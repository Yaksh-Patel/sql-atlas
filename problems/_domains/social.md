# Social: house style

**Lumenreed**, an invented social app for hobby communities (gardening, crafts, home cooking),
where people post, follow each other and like posts. Every social problem uses these tables and
conventions; a problem declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `users` | one row per account | `user_id int PK`, `handle text`, `country text`, `joined_at timestamp`, `account_status text` |
| `follows` | one row per logged follow (who follows whom, now) | `follower_id int`, `followee_id int`, `followed_at timestamp` |
| `posts` | one row per post or reply | `post_id bigint PK`, `user_id int`, `kind text`, `reply_to_post_id bigint`, `posted_at timestamp` |
| `likes` | one row per user per liked post | `user_id int`, `post_id bigint`, `liked_at timestamp` |

## Conventions

- Ids are positive integers: users from 4001, posts from 600001.
- `follows` is the current follow graph: unfollowing deletes the row. It has no primary key,
  and the same follow can appear more than once (an app retry logged it twice, with different
  `followed_at` times); repeated rows are one follow. A 2023 client bug let a few users follow
  themselves (`follower_id = followee_id`); those rows are not real follows.
- `posts.kind`: `text`, `photo`, `link`, `poll` (lower case). `reply_to_post_id` is NULL for a
  top-level post.
- `users.account_status`: `active`, `deactivated`. Deactivated accounts keep their rows.
  `users.country`: ISO 3166-1 alpha-2 codes.
- `users.handle` is unique but can change, so always key on `user_id`.
- Timestamps are `timestamp` (no time zone), read as UTC, between 2023 and 2025.
- Handles are invented; no real people, brands or networks.

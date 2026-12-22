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

## Added for later problems (2026-12-06)

| Table | Grain | Key columns |
|---|---|---|
| `phone_verifications` | one row per phone number confirmed on an account (by text-message code) | `verification_id bigint PK`, `user_id int`, `phone_number text`, `verified_at timestamp` |

- `posts.reshared_from_post_id bigint`: the post a reshare was reshared from (an original or
  another reshare); NULL for a post that isn't a reshare. It always points to an earlier post, so
  reshare chains have no cycles.
- `posts.deleted_at timestamp`: NULL while a post is up. Deleted posts keep their rows; deleting
  a post also hides everything reshared from it, at every level below.
- `phone_verifications.phone_number` is stored as typed: spaces, hyphens, full stops, round
  brackets, and a `+44`, `0044` or national `0` prefix before 10 digits. Text sign-in is UK-only.
  Numbers verified before they were stored are NULL, `''` or only spaces. Every number comes from
  the UK ranges set aside for films and TV (`07700 900xxx`, `0113 496 0xxx`, `0161 496 0xxx`,
  `020 7946 0xxx`), so none is real. Verification ids from 810001.

## Added for later problems (2026-12-09)

| Table | Grain | Key columns |
|---|---|---|
| `communities` | one row per hobby community (a topic space people post into) | `community_id int PK`, `name text`, `created_at timestamp` |
| `reports` | one row per report a member files about a post, for the community's moderators | `report_id bigint PK`, `community_id int`, `post_id bigint`, `reported_by int`, `reason text`, `reported_at timestamp`, `resolved_at timestamp` |

- Community ids from 201; report ids from 920001. Community names are short and plain
  (`Allotment Growers`, `Sourdough Circle`); names are unique but can change, so key on
  `community_id`.
- `posts.community_id int`: the community the post was made in. Every post, reply and reshare is
  made in exactly one community (never NULL).
- `posts.reactions jsonb`: the post's reaction tallies, one key per reaction type with how many
  people reacted that way, e.g. `{"like": 12, "laugh": 3}`. Keys are lower-case reaction names
  (`like`, `love`, `laugh`, `wow`, `sad`, `helpful`); a post with no reactions has `{}` (never SQL
  NULL). A tally is normally a whole JSON number (0 or more), but an older app version wrote some
  as JSON strings of digits (`"4"`, meaning 4), and a tally that failed to load is JSON `null`.
- `reports.community_id` is the community of the reported post. `resolved_at` is NULL while the
  report is open and is set when a moderator closes it (whatever the outcome); it is never before
  `reported_at`. `reports.reason`: `spam`, `abuse`, `off_topic`, `other`.

## Direct messages and bans (added 2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `direct_messages` | one row per private message from one member to another | `message_id bigint PK`, `sender_id int`, `recipient_id int`, `sent_at timestamp`, `reply_to_message_id bigint` |

- Message ids from 1100001. `sender_id <> recipient_id` always.
- `reply_to_message_id` is the message a reply answers, NULL for a message that isn't a reply.
  Only the recipient of a message can reply to it, and they can reply more than once; a reply
  can itself be answered.
- Message ids are unique but don't follow `sent_at` (messages synced late from the app get
  later ids): order by `sent_at`, not by id.
- `users.banned_at timestamp`: when trust and safety banned the account, NULL if never banned.
  Bans are never lifted. A ban is often backdated to when the abuse started, so a banned account
  can have activity after its `banned_at`. A user is banned for an event at or after
  `banned_at`.

## Onboarding checklist (added 2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `onboarding_steps` | one row per item on the new-member checklist as it is today | `step_no int PK`, `step_name text` |
| `checklist_events` | one row per thing a member did with a checklist item | `event_id bigint PK`, `user_id int`, `step_no int`, `action text`, `occurred_at timestamp` |

- `step_no` is the order the app shows the items (1, 2, 3, …). Step names are short imperatives
  (`Add a profile photo`, `Join a community`), and no two current steps share a name. Checklist event ids from 1400001.
- `checklist_events.action`: `completed`, `dismissed` (the member hid the item with "not for
  me"). Items can be done in any order; completing an item again (a new photo, a second
  community) logs another `completed` event, and a member can dismiss an item and complete it
  later, or the other way round.
- Items taken off the checklist keep their old events, so `checklist_events.step_no` can be a
  number that is no longer in `onboarding_steps` (there is no foreign key).

## Monthly posting totals (added 2026-12-22)

| Table | Grain | Key columns |
|---|---|---|
| `community_monthly_posts` | one row per community per calendar month with posts | `community_id int`, `month date`, `posts int`; PK `(community_id, month)` |

- A roll-up of `posts` by community: `posts` counts every post, reply and reshare made in the
  community in that UTC month, always 1 or more. `month` is the first day of the month.
- A month with no posts has no row, so a quiet community can have gaps, or a whole year missing.
  The table is loaded in no particular order.

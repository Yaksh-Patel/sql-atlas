---
id: 106
slug: accounts-linked-through-shared-devices
title: Accounts linked through shared devices
difficulty: hard
categories: [recursive-ctes, self-joins, ctes]
domain: gaming
ordered: false
hints:
  - "First turn devices into links between accounts: join `device_logins` to itself on `device_id`, keeping pairs of two different accounts. Keep both directions, (a, b) and (b, a): a group can be reached from any of its accounts."
  - A recursive query can then follow the links from every account. Start with each linked account paired with itself, and add every account linked to one already reached. The links go round in circles, so the recursion must stop by itself when a step finds nothing new.
  - "Combine the two parts with UNION, not UNION ALL: UNION drops (start, reached) pairs already found, so once a group is complete the next step adds no rows and the recursion ends. Then MIN(reached_id) per start account names its group."
added: 2026-12-10
---

Gravelpine Games' fair-play team wants to know which accounts are probably played by **the same
household**, so that two linked accounts can't farm ranked points off each other. The signal is
the device: accounts that have signed in on the same console or phone are **linked**.

`device_logins` has one row per account per device it has signed in on.

- Two different accounts are **directly linked** when both have a row for the same `device_id`,
  whenever they logged in.
- Links carry over, any number of steps and in either direction: an account's **group** is every
  account it can reach by following links. Links often go round in circles.
- A group is named by its smallest `player_id`.
- An account that shares no device with any other account is in no group, however many devices
  it uses.

For example, if accounts 4200 and 4100 have never used the same device, but each has shared one
with 4300, the three accounts form one group, named 4100.

Give every account in a group the name of its group.

| Column | Meaning |
|---|---|
| `player_id` | an account that shares at least one device with another account |
| `group_id` | the smallest `player_id` in that account's group |

One row per account in a group, including the account whose id names it; accounts in no group
have no row. Row order doesn't matter.

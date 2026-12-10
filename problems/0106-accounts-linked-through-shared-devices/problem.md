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
  - "A recursive CTE can then follow the links from every account: start with each linked account paired with itself, and add every account linked to one already reached. The links go round in circles, so the recursion must stop by itself when a step finds nothing new."
  - "Combine the two parts with UNION, not UNION ALL: UNION drops (start, reached) pairs already found, so once a group is complete the next step adds no rows and the recursion ends. Then MIN(reached_id) per start account names its group."
added: 2026-12-10
---

Gravelpine Games' fair-play team wants to know which accounts are probably played by **the
same household**, so that two linked accounts can't farm ranked points off each other. The
signal they use is the device: accounts that have signed in on the same console or phone are
**linked**.

`device_logins` has one row per account per device it has signed in on, with the time of that
account's first login there. A device can be used by any number of accounts, and an account
by any number of devices.

**Definitions**

- Two different accounts are **directly linked** when both have a row for the same `device_id`.
  The time of the login doesn't matter.
- Links carry over: if 3001 shares a console with 3006 and 3006 shares a phone with 3013, all
  three are in one **group**, even though 3001 and 3013 have never used the same device. A group
  is every account you can reach by following links, any number of steps, in either direction.
  Links often go round in a circle (A with B, B with C, C with A).
- A group is named by its **smallest `player_id`**.
- An account that shares no device with any other account is in no group and has **no row**,
  however many devices it uses. A device used by one account links nothing.

For example, in the sample 3008 and 3002 have never shared a device, but both have shared one
with 3012, so 3002, 3008 and 3012 are one group, named 3002.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `player_id` | an account that shares at least one device with another account |
| `group_id` | the smallest `player_id` in that account's group |

Return one row per account in a group (the account whose id names the group has a row too,
with its own id as `group_id`). Row order doesn't matter.

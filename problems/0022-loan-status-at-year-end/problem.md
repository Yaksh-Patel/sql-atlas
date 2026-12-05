---
id: 22
slug: loan-status-at-year-end
title: Each loan's status at the 2024 year end
difficulty: medium
categories: [dedup, window-functions]
domain: finance
ordered: false
hints:
  - Keep only the changes made before 2025 first, then find each loan's latest one among those.
  - Number each loan's changes from the latest backwards. What decides the order when two changes have the same changed_at?
  - ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at DESC, change_id DESC) = 1, over the changes before 2025-01-01.
added: 2026-12-06
---

Quillfield Bank's credit risk team is preparing its year-end report and needs **every loan's
status as it stood at the close of 31 December 2024**.

Every change to a loan's status is recorded in `loan_status_changes`, with the time it took
effect (`changed_at`, a UTC timestamp). A loan's status at a given moment is the status of its
**latest change at or before that moment**. Changes from 1 January 2025 onwards hadn't happened
yet at the year end and must be ignored. A loan whose changes all come after 2024 didn't exist
yet and is left out.

Statuses can go backwards (a loan in arrears can become `active` again), so the latest status is
not necessarily the "highest" one. `change_id` is assigned when a change is recorded, which is
not always in `changed_at` order: corrections are sometimes backdated.

**Ties:** a batch job sometimes records two changes for the same loan with exactly the same
`changed_at`. When that happens, the change with the **higher `change_id`** wins.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `loan_id` | the loan |
| `status` | its status at the close of 31 December 2024 |
| `status_since` | the `changed_at` of the change that set that status (a `timestamp`) |

Return exactly one row per loan. Row order doesn't matter.

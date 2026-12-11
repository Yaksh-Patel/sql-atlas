---
id: 22
slug: loan-status-at-year-end
title: Each loan's status at the 2024 year end
difficulty: medium
categories: [dedup, window-functions]
domain: finance
ordered: false
hints:
  - Keep only the changes that took effect before 2025 first, then find each loan's latest one among those. Doing it the other way round loses loans that changed again in 2025.
  - "Number each loan's changes from the latest backwards, giving exactly one row number 1 per loan. What decides the order when two changes have the same `changed_at`? Not `change_id` on its own: backdated corrections get high ids."
  - ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at DESC, change_id DESC) = 1, over the changes before 2025-01-01.
added: 2026-12-06
---

Quillfield Bank's credit risk team is preparing its year-end report and needs **every loan's
status as it stood at the close of 31 December 2024**.

Each change to a loan's status is a row in `loan_status_changes`, with the time it took effect
(`changed_at`, UTC). A loan's status at a moment is the status of its **latest change at or
before that moment**, so only changes up to 23:59:59 on 31 December 2024 count; a change at
midnight on 1 January 2025 or later is ignored. A loan whose changes all come after 2024 didn't
exist yet and is left out. Statuses can go backwards (arrears, then `active` again).
`change_id` follows the order changes were recorded, not `changed_at`: corrections are
sometimes backdated.

When two changes for a loan have exactly the same `changed_at`, the one with the higher
`change_id` is the later. For example, a loan with `in_arrears` (id 90012) and `defaulted`
(id 90013), both at 02:00 on 2 December 2024, stood at `defaulted` since then; a loan `active`
since 1 March 2024 that went `in_arrears` on 6 January 2025 stood at `active`.

| Column | Meaning |
|---|---|
| `loan_id` | the loan |
| `status` | its status at the close of 31 December 2024 |
| `status_since` | the `changed_at` of that latest change (a timestamp), even when the change before it recorded the same status |

Exactly one row per loan. Row order doesn't matter.

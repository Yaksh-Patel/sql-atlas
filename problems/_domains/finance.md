# Finance: house style

**Quillfield Bank**, a small retail bank with current accounts, savings and credit cards. Its
tables are customers, their accounts, the transactions posted to them, and loans. Every finance
problem uses these tables and conventions; a problem declares only the tables and columns it
needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `customers` | one row per customer | `customer_id int PK`, `full_name text`, `city text`, `joined_on date` |
| `accounts` | one row per account | `account_id int PK`, `customer_id int`, `account_type text`, `opened_at timestamp`, `closed_at timestamp`, `opening_balance numeric(12,2)` |
| `transactions` | one row per posted transaction | `txn_id bigint PK`, `account_id int`, `direction text`, `amount numeric(12,2)`, `posted_at timestamp`, `description text` |
| `loans` | one row per loan | `loan_id int PK`, `customer_id int`, `principal numeric(12,2)`, `annual_rate numeric(5,2)`, `issued_on date`, `status text` |
| `loan_status_changes` | one row per change of a loan's status | `change_id bigint PK`, `loan_id int`, `status text`, `changed_at timestamp` |

## Conventions

- Ids are positive integers: customers from 1, accounts from 5001, transactions from 70001,
  loans from 301.
- `accounts.account_type` is one of `current`, `savings`, `credit_card` (lower case).
  `accounts.closed_at` is NULL while the account is open.
- `accounts.opening_balance` is the account's balance before its first row in `transactions`,
  never negative. The balance after any transaction is the opening balance plus the credits and
  minus the debits posted up to it, in posting order (`posted_at`, then `txn_id` for rows posted
  at the same moment). `txn_id` otherwise follows posting order, except for late postings, which
  get a later id but a backdated `posted_at`.
- `transactions.direction` is `credit` (money into the account) or `debit` (money out of it).
  `amount` is always positive; the direction gives the sign.
- `transactions.account_id` is NULL for a payment the bank received but hasn't matched to an
  account yet (an unrecognised reference). Those rows belong to no account.
- `transactions` holds posted transactions only; there are no pending or reversed rows.
- `loans.status` is one of `active`, `repaid`, `defaulted`.
- `loan_status_changes` is the history behind `loans.status`: a loan's first row is its issue
  (`active`), and each later row is the status it moved to. `status` uses the `loans` values plus
  `in_arrears` (an active loan with a missed payment). A loan can move back, e.g. from
  `in_arrears` to `active`, or from `repaid` to `active` when a final repayment bounces. Ids
  start from 90001 and are assigned when a change is recorded, which is not always in
  `changed_at` order (corrections are sometimes backdated).
- Money is `numeric(12,2)` in one currency; transaction amounts range from 1.00 to 25,000.00.
- Timestamps are `timestamp` (no time zone), read as UTC, between 2023 and 2025. A period
  named in a statement ("in March 2025") covers whole UTC calendar days, the whole of its last
  day included.
- Names are invented and varied; no real people or brands.

## Card categories and cheques (added 2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `transactions` (extra column) | | `merchant_category text` |
| `cheques` | one row per cheque presented for payment | `cheque_id bigint PK`, `account_id int`, `cheque_number int`, `amount numeric(12,2)`, `presented_at timestamp` |

- `transactions.merchant_category` is set on card payments made at a merchant, purchases
  (`debit`) and refunds (`credit`) alike, on any account type; lower snake case: `groceries`,
  `dining`, `travel`, `fuel`, `entertainment`, `online_retail`, `health`. It is NULL on everything
  else (transfers, direct debits, salaries, card repayments). A card refund is a `credit` with a
  merchant category.
- Cheque ids from 820001 (not in time order). `cheque_number` is the serial printed on the cheque,
  six digits; numbers are per account, so two accounts' chequebooks can use the same numbers.
  The same cheque is sometimes recorded twice (a clearing file loaded twice, or a re-presented
  cheque), so `(account_id, cheque_number)` is not unique. `cheque_number` is NULL when the
  scanner couldn't read it.

## Customer contact (added 2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `customer_emails` | one row per email sent to a customer | `email_id bigint PK`, `customer_id int`, `sent_at timestamp`, `template text`, `bounced boolean` |
| `letters` | one row per letter posted to a customer | `letter_id bigint PK`, `recipient_id int`, `posted_on date`, `letter_type text` |

- The two come from different systems: `letters.recipient_id` is a customer id, the same thing
  as `customer_emails.customer_id`, and a letter has only a posting date, no time.
- Email ids from 410001, letter ids from 650001.
- `customer_emails.template` is lower snake case: `statement_ready`, `payment_reminder`,
  `rate_change`, `card_expiry`. `bounced` is true when the email was rejected and never reached
  the customer.
- `letters.letter_type` is lower snake case: `statement`, `arrears_notice`, `rate_change`,
  `card_expiry`, `annual_summary`. Several letters can be posted to one customer on the same day.

## Loan repayments (added 2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `loans` (extra column) | | `monthly_payment numeric(12,2)` |

- `loans.annual_rate` is the yearly interest rate in percent: `6.90` means 6.90% a year. A rate
  of `0.00` is an interest-free loan.
- `loans.monthly_payment` is the fixed instalment agreed at issue. It is always more than the
  first month's interest, so every loan is paid off in the end.
- Interest is charged monthly on the balance outstanding: the balance × `annual_rate` ÷ 1200,
  rounded to the nearest penny (halves up) **every month**, before the payment is taken.
  Payment *n* is due *n* calendar months after `issued_on` (Postgres `date + interval`: the same
  day number, or the month's last day when the month is shorter). The last payment is whatever
  clears the balance exactly, usually less than the instalment.

## Exchange rates (added 2026-12-14)

| Table | Grain | Key columns |
|---|---|---|
| `fx_rates` | one row per currency per business day | `currency text`, `rate_date date`, `open_rate numeric(12,4)`, `close_rate numeric(12,4)`; primary key `(currency, rate_date)` |

- The treasury desk records the rate at which the bank exchanges its own currency for each
  foreign currency it trades: how many units of the foreign currency one unit of the bank's
  currency buys (about 1.16 euros, about 184 yen). Rates have 4 decimal places, always positive.
- `currency` is an upper-case three-letter code (`EUR`, `USD`, `JPY`, `CHF`, `SEK`, …). The bank's
  own currency has no row.
- `open_rate` is the first rate of the business day and `close_rate` the last; both are always
  set. The rates are invented, not real market data.
- There are rows only for business days: weekends and bank holidays have none. A currency the
  desk started trading recently has a short history, sometimes a single day.
- Dates run from 2023 to 2025.

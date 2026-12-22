# Marketing: house style

**Brightfern**, an invented online plant-and-garden shop, and its in-house marketing team. Its
tables track ad campaigns, the clicks they bring in and what they cost. A problem declares only
the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `campaigns` | one row per campaign | `campaign_id int PK`, `name text`, `channel text`, `start_date date`, `end_date date`, `budget numeric(10,2)`, `spend numeric(10,2)` |
| `clicks` | one row per ad click | `click_id bigint PK`, `campaign_id int`, `visitor_id int`, `clicked_at timestamp`, `device text`, `is_bot boolean` |
| `daily_spend` | one row per campaign per day with spend | `campaign_id int`, `spend_date date`, `amount numeric(10,2)` |
| `conversions` | one row per order that followed a click | `conversion_id int PK`, `click_id bigint`, `converted_at timestamp`, `revenue numeric(10,2)` |
| `orders` | one row per shop order, clicked or not | `order_id int PK`, `visitor_id int`, `ordered_at timestamp`, `order_total numeric(10,2)` |

## Conventions

- Ids are positive integers: campaigns from 1, clicks from 10000, conversions from 500,
  visitors from 1000, orders from 80000.
- `campaigns.channel` is one of `search`, `social`, `email`, `display`, `video` (lower case).
- `campaigns.name` is a short title such as `Spring bulbs` or `Herb kit launch`; names can
  repeat when a campaign is re-run, so always key on `campaign_id`.
- `campaigns.end_date` is NULL while a campaign is still running. `campaigns.budget` is NULL
  when no cap was set. `campaigns.spend` is the total spent to date, NULL until the first
  invoice arrives.
- `visitor_id` is the shop's first-party cookie id, the same in `clicks` and `orders`.
  `orders.visitor_id` is NULL when the shopper had cookies blocked; `clicks.visitor_id` is
  never NULL.
- `clicks.device`: `mobile`, `desktop`, `tablet`. `clicks.is_bot` is true for clicks the ad
  platform flagged as automated traffic; it is never NULL.
- Money is `numeric(10,2)` in one currency; campaign spend ranges from 50.00 to 20,000.00.
- Dates are `date`; timestamps are `timestamp` (no time zone), read as UTC, between 2024 and
  2026.

## Added 2026-12-06

| Table | Grain | Key columns |
|---|---|---|
| `clicks` (extra column) | one row per ad click | `landing_url text`: the full landing-page URL the ad sent the visitor to |
| `site_events` | one row per tracked visitor action on the site | `event_id bigint PK`, `visitor_id int`, `event_type text`, `occurred_at timestamp` |

- `clicks.landing_url` is never NULL and looks like
  `https://brightfern.example/<path>?<parameters>#<fragment>`; the query string and the fragment
  are optional. Parameters are `name=value` pairs joined by `&` in any order, with lower-case
  names: `utm_campaign`, `utm_source`, `utm_medium`, `utm_content`, `utm_term`, plus
  `orig_utm_campaign` (added by the share button) and `utm_campaign_id`. `utm_campaign` values
  are typed by hand, so their case varies.
- `site_events.event_type` is one of `ad_click`, `signup`, `purchase`, `page_view`,
  `basket_add` (lower case). Event ids start from 1 and are unique, but don't follow
  `occurred_at` (events arrive late and are backfilled): order by time, not by id. A visitor can repeat any event, and nothing
  forces the steps to happen in funnel order.

## Added 2026-12-09

| Table | Grain | Key columns |
|---|---|---|
| `newsletter_signups` | one row per newsletter form submission | `signup_id int PK`, `email text`, `source text`, `signed_up_at timestamp` |
| `customers` | one row per shop customer account | `customer_id int PK`, `email text`, `country text`, `is_vip boolean`, `marketing_opt_in boolean`, `unsubscribed_at timestamp`, `last_order_at timestamp` |
| `suppression_list` | one row per do-not-email entry | `suppression_id int PK`, `customer_id int`, `reason text`, `added_at timestamp` |

- `newsletter_signups.email` is stored exactly as typed: any case, possibly padded with spaces,
  possibly with a `+tag` before the `@`; NULL, empty or all spaces when the form was sent blank.
  Signup ids start from 1. `source` is one of `footer`, `checkout`, `popup`, `quiz` (lower case,
  never NULL). Email domains end in `.example` (`leafmail.example`, `post.example`,
  `inbox.example`, `greenhouse.example`).
- Customer ids start from 5000. `customers.country` is an upper-case ISO code (`GB`, `IE`, `NL`,
  `DE`, `FR`, `BE`, `US`), never NULL. `is_vip` is never NULL. `marketing_opt_in` is NULL when
  the customer was never asked. `unsubscribed_at` is NULL unless they unsubscribed;
  `last_order_at` is NULL for a customer who has never ordered.
- `suppression_list.reason` is one of `complaint`, `bounced`, `legal_request`. Its
  `customer_id` is NULL when the address couldn't be matched to a customer, so a NOT IN over it
  needs care. Suppression ids start from 1.

## Added 2026-12-10

| Table | Grain | Key columns |
|---|---|---|
| `campaigns` (extra column) | | `daily_cap numeric(10,2)`: the most the team means to spend in one calendar day; NULL when no daily cap is set |
| `ad_charges` | one row per charge the ad platform bills | `charge_id bigint PK`, `campaign_id int`, `charged_at timestamp`, `amount numeric(10,2)` |

- `daily_cap` is separate from the campaign's total `budget` and is not enforced by the ad
  platform, so a day's spend can go over it. Caps range from 40.00 to 400.00.
- The platform bills a campaign several times a day (one to five charges is typical); a day's
  spend is the sum of its charges on that UTC calendar date (`charged_at::date`). Charge ids start
  from 700001 and are not in time order. `amount` is positive, never NULL. A campaign can have
  days with no charges at all.
- `daily_spend` (one row per campaign per day) is the already-summed view of the same money; a
  problem uses one or the other, never both.

## Added 2026-12-10 (post-purchase survey)

| Table | Grain | Key columns |
|---|---|---|
| `survey_responses` | one row per submitted post-purchase survey | `response_id int PK`, `customer_id int`, `survey_version smallint`, `submitted_at timestamp`, `answers jsonb` |

- Response ids start from 1; `customer_id` is a `customers` id (from 5000). `survey_version` is
  1, 2 or 3.
- `answers` is a JSON object with one key per question **shown**, in lower snake case:
  `delivery_rating` and `packaging_rating` (JSON numbers 1 to 5), `plant_condition` (`perfect`,
  `minor damage`, `damaged`), `heard_from` (`friend`, `search`, `instagram`, `podcast`,
  `newsletter`), `would_recommend` (JSON boolean) and `comments` (free text). Version 1 asks
  `delivery_rating`, `plant_condition`, `comments`; version 2 adds `packaging_rating` and
  `heard_from`; version 3 drops `plant_condition` and adds `would_recommend`. `heard_from` is only
  shown on a first order. A missing key means the question wasn't shown.
- A skipped question is JSON `null` in any version. A skipped text question (`plant_condition`,
  `heard_from`, `comments`) can instead be a string that is empty or only spaces, also in any
  version, so treat both forms as skipped. A skipped `would_recommend` is JSON `null`. `{}` is a
  survey closed before any question was shown.

## Added 2026-12-10 (daily ad stats and touches)

| Table | Grain | Key columns |
|---|---|---|
| `daily_ad_stats` | one row per campaign per day the ad platform reports | `campaign_id int`, `stat_date date`, `impressions int`, `clicks int` (PK `campaign_id, stat_date`) |
| `touches` | one row per marketing touch a visitor had | `touch_id bigint PK`, `visitor_id int`, `channel text`, `touched_at timestamp` |

- `daily_ad_stats.impressions` (times the ads were shown) and `clicks` (times they were clicked)
  are whole numbers, never NULL, with `clicks <= impressions`. Typical days run from a few hundred
  to 6,000 impressions, launch days up to 120,000; rates are mostly 0.2% to 5%. A paused day can
  still have a row with 0 and 0; a campaign that never went live has no rows. `clicks` here is the
  platform's daily count, not the `clicks` table: a problem uses one or the other.
- `touches` are the visitor's marketing contacts across channels (an ad click, a click in an
  email, a visit from a social post). `channel` uses the `campaigns.channel` values. Touch ids
  start from 900001 and are not in time order, and two touches of one visitor can share a moment; `visitor_id` is never NULL and matches
  `orders.visitor_id`. A touch has no link to an order: which touches led to an order is for the
  problem to define (usually a lookback window before `ordered_at`).

## Added 2026-12-13

- `daily_spend` has at most one row per campaign per date (primary key `campaign_id,
  spend_date`) and no row at all for a day the campaign spent nothing, so a campaign's dates can
  have gaps of a day or of weeks. `amount` is positive and never NULL, typically 20.00 to 600.00;
  a capped campaign often spends exactly its cap, so equal amounts are common. The table has no
  id, and rows are stored in no particular order (late invoices are backfilled): order by
  `spend_date`, never by how the rows were loaded.

## Added 2026-12-22

- `campaigns.channel` is never NULL, and several campaigns can share a channel. A channel's spend is
  the spend of all its campaigns. A campaign can have no `daily_spend` rows at all, so a channel can
  exist in `campaigns` without ever having spent anything.

# E-commerce: house style

A mid-sized online shop, **Lantern & Loom**, selling homeware, kitchen goods and stationery.
Every e-commerce problem uses these tables and conventions; a problem declares only the tables
and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `customers` | one row per customer | `customer_id int PK`, `full_name text`, `email text`, `city text`, `signed_up_at timestamp` |
| `products` | one row per product | `product_id int PK`, `name text`, `category text`, `list_price numeric(10,2)` |
| `orders` | one row per order | `order_id int PK`, `customer_id int`, `status text`, `payment_method text`, `amount numeric(10,2)`, `ordered_at timestamp` |
| `order_items` | one row per product line in an order | `order_id int`, `product_id int`, `quantity int`, `unit_price numeric(10,2)` |
| `returns` | one row per returned line | `return_id int PK`, `order_id int`, `product_id int`, `returned_at timestamp`, `reason text` |

## Conventions

- Ids are positive integers: customers from 1, products from 100, orders from 1000.
- `orders.status` is one of `pending`, `shipped`, `delivered`, `cancelled`, `returned` (lower
  case).
- `orders.payment_method` is one of `card`, `paypal`, `gift_card`, `bank_transfer`, or NULL when
  not recorded.
- Money is `numeric(10,2)` in one currency. Order amounts (`orders.amount`) range from 2.50 to
  900.00. Product and unit prices (`list_price`, `unit_price`, `price`) are at most 900.00 but can
  go below 2.50: small add-ons such as gift tags and labels cost as little as 0.30. No negative
  amounts.
- `products.category`: `kitchen`, `lighting`, `textiles`, `stationery`, `garden`.
- Timestamps are `timestamp` (no time zone), read as UTC, between 2023 and 2025.
- Names are invented and varied; no real people or brands.
- `order_items` normally has one line per product per order. A problem may allow the same
  product on more than one line of an order (a quantity split over two lines); it then says so in
  its statement and leaves the primary key off `order_items`. Every order has at least one line.

## Gift bundles (added 2026-12-06)

| Table / column | Meaning |
|---|---|
| `products.kind text` | `item` (sold on its own) or `bundle` (a gift bundle made of other products). An item's `list_price` may be NULL when it hasn't been priced yet; a bundle's `list_price` is the bundle's own selling price, and can be NULL too. |
| `bundle_components` | one row per component of a bundle: `bundle_id int`, `component_id int`, `quantity int` (1 or more), primary key `(bundle_id, component_id)`. A component may itself be a bundle; bundles never contain themselves, directly or indirectly. |

## Trade accounts (added 2026-12-10)

Cafés, gift shops and boutiques buy through a trade account, in larger quantities, with a
volume discount per order line.

| Table / column | Meaning |
|---|---|
| `trade_lines` | one row per line on a trade order: `line_id int PK` (from 5000), `order_id int`, `product_id int`, `quantity int` (1 or more, up to a few hundred), `unit_price numeric(10,2)` (list price of one unit). Line totals can run to a few thousand, above the 900.00 cap on retail order amounts. |
| `volume_tiers` | the volume discount bands: `tier_id int PK`, `from_unit int`, `to_unit int` (NULL for an open top tier), `discount_pct int` (whole percent). A tier covers the units numbered `from_unit` to `to_unit` on a line, both included. Tiers never overlap and may leave gaps; the table may be empty. |

## Price history (added 2026-12-10)

| Table / column | Meaning |
|---|---|
| `price_history` | one row per period with one price for one product: `product_id int`, `price numeric(10,2)`, `valid_from timestamp`, `valid_to timestamp`, primary key `(product_id, valid_from)`. A period is half-open: `valid_from` included, `valid_to` not, so at the moment of a change the new price applies. `valid_to` is NULL for the price still current. Prices can change at any time of day; a product's periods never overlap, may leave a gap (off sale for a while), and a withdrawn product has no current row. |

A problem that prices orders from `price_history` declares `order_items` without `unit_price`
(the price comes from the history at `orders.ordered_at`).

## Product page events (added 2026-12-13)

| Table / column | Meaning |
|---|---|
| `product_events` | one row per thing a shopper did on a product page: `event_id int PK` (from 1), `product_id int`, `customer_id int` (NULL for a visitor who wasn't signed in), `event_type text`, `occurred_at timestamp`. |

- `event_type` is one of `view` (the page was opened), `basket_add`, `wishlist_add` or
  `purchase` (the product was paid for), lower case.
- A product can have any number of events, or none; the same shopper can view a product many
  times and buy it more than once. Event ids don't follow time, and two events can share a moment.
- The basket empties at midnight, so every `basket_add` and `purchase` comes after a `view` of
  the same product earlier the same day (or at the same moment).
- In problems that use `product_events`, `products.category` may be NULL: a new product not yet
  filed under a category.

## Suppliers (added 2026-12-14)

| Table / column | Meaning |
|---|---|
| `suppliers` | one row per supplier the shop buys from: `supplier_id int PK` (from 1), `name text`. |
| `products.supplier_id int` | the product's supplier. Every product has exactly one; a supplier can supply products in several categories. |

- A problem that needs only the supplier's id declares `products.supplier_id` and leaves out the
  `suppliers` table.

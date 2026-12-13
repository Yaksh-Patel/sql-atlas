## Approach

Start from `products`, so every product (and so every category) has at least one row, and
`LEFT JOIN` its 2025 events. The 2025 test goes **in the join condition**: a product with no
2025 events then keeps one row with NULLs on the event side, instead of disappearing.

After the join there is one row per event, so a product viewed 40 times sits on 40 rows. Every
count therefore counts **different products**, and each step picks its own event type:

```sql
COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'view') AS viewed
```

`COUNT(DISTINCT p.product_id)` gives the products a category lists, empty-handed ones included.
`COUNT(DISTINCT e.product_id)` skips the NULL of a product with no events, so a category with
nothing viewed gets 0, not 1.

The rate divides once, with a decimal and a guard:

```sql
ROUND(100.0 * bought / NULLIF(viewed, 0), 1)   -- each name stands for its COUNT(DISTINCT …) FILTER (…)
```

`100.0` makes the division keep its fraction, and `NULLIF` turns a 0 `viewed` into NULL, so the
rate is blank instead of a division-by-zero error. Finally `ORDER BY buy_rate_pct DESC NULLS
LAST, category`: in a descending sort Postgres puts NULLs first unless told otherwise.

`COUNT(DISTINCT CASE WHEN e.event_type = 'view' THEN e.product_id END)` is the same count
written without `FILTER`, and works in any database. Another way is to reduce the events to one
row per product first, with a true/false flag for each step, and then count the flags per
category; that needs no `DISTINCT` at all.

## Common mistakes

- **Counting events.** `COUNT(*) FILTER (WHERE e.event_type = 'view')` counts views, not viewed
  products, so one best-seller can outweigh the whole range. The same goes for `products`:
  `COUNT(*)` after the join counts a product once per event.
- **An inner join, or the year in `WHERE`.** Both drop the products with no 2025 events. A
  category where nothing happened vanishes, and the others list fewer products than they have.
  `LEFT JOIN … WHERE e.occurred_at >= '2025-01-01'` behaves exactly like an inner join, because
  the NULL row fails the test.
- **`COUNT(*)` over a LEFT JOIN.** If you count each step in its own subquery and attach it to the
  list of categories, the category with nothing viewed still has one row (all NULLs on the
  right), so `COUNT(*)` reports 1 viewed product. Count a column from the right-hand table.
- **Whole-number division.** `100 * bought / viewed` divides two whole numbers, so 1 of 3 is 33,
  not 33.3.
- **No guard, or the wrong one.** Without `NULLIF` the first category with nothing viewed stops
  the query. `COALESCE(…, 0)` gives 0.0 instead, which says "viewed but never bought": a
  different fact.
- **The wrong denominator.** The buy rate is over the viewed products, not every product listed.
- **Other event types and other years.** A wishlist add isn't a view. Without the 2025 window,
  older events count; `BETWEEN '2025-01-01' AND '2025-12-31'` stops at midnight at the start of
  31 December and loses that day.
- **Products with no category.** Grouping by `category` makes a blank group of their own; leave
  them out.
- **Blank rates first.** `ORDER BY buy_rate_pct DESC` alone puts the blanks at the top.

## In an interview

Say early that a per-category funnel counts entities (products), not events, and that every
category should appear even if nothing happened in it. Mention why the date filter belongs in
the `ON` clause of a `LEFT JOIN`, and say what a zero denominator should show: blank (NULL) is
honest; 0 would claim something was viewed and not bought.

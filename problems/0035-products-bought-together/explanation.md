## Approach

Build the pipeline in four steps, all from delivered orders:

1. **Baskets**: one row per order and product, with `SELECT DISTINCT order_id, product_id`
   over the delivered lines. This removes split lines before anything is counted.
2. **Product counts**: `COUNT(*)` per product over the baskets gives `orders_with_a` and
   `orders_with_b`. The total is the number of delivered orders.
3. **Pairs**: join the baskets to themselves on the order, keeping only the side where the
   right product has the higher id:

   ```sql
   JOIN baskets b ON b.order_id = a.order_id AND b.product_id > a.product_id
   ```

   The strict `>` does two jobs at once: each unordered pair is produced once, with the lower id
   on the left, and a product never pairs with itself.
4. **Score and rank**: join each pair to both product counts, compute lift in numeric, and keep
   the first five rows under the full sort key:

   ```sql
   ROUND(p.orders_together * t.delivered_orders::numeric / (pa.orders_with * pb.orders_with), 2) AS lift
   ```

The sort key ends in `product_a, product_b`, which is unique per row, so `LIMIT 5` always
cuts in the same place even when pairs tie on both counts and lift.

## Common mistakes

- **`<>` instead of `<` in the self-join.** Every pair comes out twice, as (A, B) and
  (B, A), so a duplicate takes up one of the five places.
- **Counting lines instead of orders.** Without the `DISTINCT`, a product split over two lines
  of an order doubles that order's pairs and its product count, which changes both
  `orders_together` and the lift.
- **Forgetting the status filter.** Cancelled, pending and returned orders add pairs that never
  reached a customer.
- **Integer division.** All three counts are integers, so `together * total / (a * b)` truncates
  to a whole number before `ROUND` sees it. Cast one side to `numeric` first.
- **The wrong total.** Taking the total from the self-join result counts only orders with at
  least two products. Single-product orders still count towards the total and towards each
  product's own count, and leaving them out inflates every lift.
- **An incomplete tie-breaker.** Sorting by `orders_together` and then by product id skips the
  lift, so a weaker pair can take a place from a stronger one.

## In an interview

Mention that ranking by raw co-occurrence favours best sellers, which turn up with everything,
while ranking by lift alone favours rare pairs seen once or twice. In practice you set a minimum
`orders_together` (support) and then rank by lift, or combine the two as here.

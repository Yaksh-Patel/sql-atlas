## Approach

1. **Qualify at the level of customer and product.** Group the delivered lines by both, and keep the
   groups that span two or more orders:

```sql
HAVING COUNT(DISTINCT o.order_id) >= 2
```

An order can hold the same product on two lines, so the lines have to be counted by order. The same
grouping gives the spend, with every line included.

2. **Number the repeat buys.** `ROW_NUMBER` per customer, by spend and then `product_id`, gives each
   product its own place, even when two are level.

3. **Fold them into one row per customer.** The names want three rows and the total wants all of them.
   A `FILTER` on the one aggregate settles it, because the other rows stay in the group:

```sql
STRING_AGG(name, ', ' ORDER BY place) FILTER (WHERE place <= 3)
```

`COUNT(*) - 3` is then the number left unnamed, and `SUM(spend)` still covers everything. A `CASE` adds
the ending only when there are more than three.

## Common mistakes

- **Counting lines or units.** `COUNT(*)` and `SUM(quantity)` both turn one large order into a repeat
  buy.
- **Testing the customer instead of the product.** Someone with ten orders may never have bought the
  same thing twice.
- **Keeping only the first three places in `WHERE`.** The fourth product onwards is gone before the
  count and the total are worked out.
- **Using `RANK`.** A tie for third place names four products.
- **Leaving the order out of `STRING_AGG`.** The names may come out right on a small table and in some
  other order on a bigger one.
- **Adding the ending every time.** Exactly three repeat buys should not read `+ 0 more`.

## In an interview

Say the two grains out loud before writing: "I qualify per customer and product, then report per
customer." Then ask how ties should be broken and whether the total covers the hidden items; a line
that ends in "+ 2 more" leaves both open. It is also fair to say that the text is for display, and that
you would keep the numbers in columns of their own.

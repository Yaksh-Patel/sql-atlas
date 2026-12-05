## Approach

Two steps: compute each product's revenue (`SUM(oi.quantity * oi.unit_price)`, joined to
`products` for the category), then rank products within their category and keep ranks 1 and 2:

```sql
DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS revenue_rank
```

"The two highest distinct revenue amounts" is exactly what `DENSE_RANK` numbers: tied rows share
a rank and the next amount gets the next number, with no gap.

## Common mistakes

- **`RANK()`** leaves a gap after a tie: two products tied for first are both rank 1, and the
  next product is rank 3, so it disappears.
- **`ROW_NUMBER()`** gives tied products different numbers, so it keeps exactly two products and
  drops the rest of a tie, picking arbitrarily.
- **No `PARTITION BY`** ranks every product against every other, so a big category crowds out
  the small ones.
- **`SUM(unit_price)`** forgets the quantity; **`list_price`** ignores discounts.
- **Starting from `products` with a `LEFT JOIN`** gives unsold products a NULL revenue, and in
  Postgres `ORDER BY … DESC` puts NULLs *first*, so they take the top rank. The inner join leaves
  them out, as the statement asks.

## In an interview

When a question says "top N", ask how ties should be handled before writing any SQL. Each of
`ROW_NUMBER`, `RANK` and `DENSE_RANK` answers a different version of the question.

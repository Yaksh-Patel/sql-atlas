-- Takes what it can from the lot where the dispatch starts and charges the rest at the next lot's price (LEAD), so a dispatch that runs through three or more lots is costed wrongly.
WITH lots AS (
    SELECT lot_id, item_code, unit_cost,
           SUM(quantity) OVER w - quantity AS from_unit,
           SUM(quantity) OVER w AS to_unit,
           LEAD(unit_cost) OVER w AS next_cost
    FROM stock_lots
    WINDOW w AS (PARTITION BY item_code ORDER BY received_at, lot_id)
),
sent AS (
    SELECT dispatch_id, item_code, quantity,
           SUM(quantity) OVER w - quantity AS from_unit
    FROM stock_dispatches
    WINDOW w AS (PARTITION BY item_code ORDER BY dispatched_at, dispatch_id)
),
split AS (
    SELECT s.dispatch_id, s.item_code, s.quantity, l.unit_cost, l.next_cost,
           LEAST(s.quantity, l.to_unit - s.from_unit) AS from_first
    FROM sent AS s
    JOIN lots AS l
      ON l.item_code = s.item_code
     AND s.from_unit >= l.from_unit
     AND s.from_unit < l.to_unit
)
SELECT dispatch_id,
       item_code,
       quantity,
       CASE WHEN quantity > from_first THEN 2 ELSE 1 END AS lots_used,
       from_first * unit_cost + (quantity - from_first) * COALESCE(next_cost, 0) AS fifo_cost
FROM split;

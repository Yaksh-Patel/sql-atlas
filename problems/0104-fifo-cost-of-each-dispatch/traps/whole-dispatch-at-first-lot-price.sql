-- Finds the lot that holds a dispatch's first unit and charges the whole dispatch at that lot's price, as if a dispatch never ran past the end of a lot.
WITH lots AS (
    SELECT lot_id, item_code, unit_cost,
           SUM(quantity) OVER w - quantity AS from_unit,
           SUM(quantity) OVER w AS to_unit
    FROM stock_lots
    WINDOW w AS (PARTITION BY item_code ORDER BY received_at, lot_id)
),
sent AS (
    SELECT dispatch_id, item_code, quantity,
           SUM(quantity) OVER w - quantity AS from_unit
    FROM stock_dispatches
    WINDOW w AS (PARTITION BY item_code ORDER BY dispatched_at, dispatch_id)
)
SELECT s.dispatch_id,
       s.item_code,
       s.quantity,
       1 AS lots_used,
       s.quantity * l.unit_cost AS fifo_cost
FROM sent AS s
JOIN lots AS l
  ON l.item_code = s.item_code
 AND s.from_unit >= l.from_unit
 AND s.from_unit < l.to_unit;

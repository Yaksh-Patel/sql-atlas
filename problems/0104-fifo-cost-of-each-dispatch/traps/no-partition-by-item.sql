-- Runs the totals without PARTITION BY item_code, so every item's unit numbers carry on from the other items' and dispatches are matched to the wrong lots.
WITH lots AS (
    SELECT lot_id, item_code, unit_cost,
           SUM(quantity) OVER w - quantity AS from_unit,
           SUM(quantity) OVER w AS to_unit
    FROM stock_lots
    WINDOW w AS (ORDER BY received_at, lot_id)
),
sent AS (
    SELECT dispatch_id, item_code, quantity,
           SUM(quantity) OVER w - quantity AS from_unit,
           SUM(quantity) OVER w AS to_unit
    FROM stock_dispatches
    WINDOW w AS (ORDER BY dispatched_at, dispatch_id)
)
SELECT s.dispatch_id,
       s.item_code,
       s.quantity,
       COUNT(*) AS lots_used,
       SUM((LEAST(s.to_unit, l.to_unit) - GREATEST(s.from_unit, l.from_unit)) * l.unit_cost) AS fifo_cost
FROM sent AS s
JOIN lots AS l
  ON l.item_code = s.item_code
 AND l.from_unit < s.to_unit
 AND s.from_unit < l.to_unit
GROUP BY s.dispatch_id, s.item_code, s.quantity;

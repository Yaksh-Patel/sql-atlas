-- Orders the running totals by time alone: under the default RANGE frame, two lots received at the same moment (or two dispatches sent at the same moment) get the same total, so their unit ranges overlap.
WITH lots AS (
    SELECT lot_id, item_code, unit_cost,
           SUM(quantity) OVER w - quantity AS from_unit,
           SUM(quantity) OVER w AS to_unit
    FROM stock_lots
    WINDOW w AS (PARTITION BY item_code ORDER BY received_at)
),
sent AS (
    SELECT dispatch_id, item_code, quantity,
           SUM(quantity) OVER w - quantity AS from_unit,
           SUM(quantity) OVER w AS to_unit
    FROM stock_dispatches
    WINDOW w AS (PARTITION BY item_code ORDER BY dispatched_at)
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

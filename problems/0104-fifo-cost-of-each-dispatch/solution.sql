WITH lots AS (
    -- Each lot as a range of unit numbers in its item's FIFO queue:
    -- units from_unit + 1 to to_unit.
    SELECT lot_id, item_code, unit_cost,
           SUM(quantity) OVER w - quantity AS from_unit,
           SUM(quantity) OVER w AS to_unit
    FROM stock_lots
    WINDOW w AS (PARTITION BY item_code ORDER BY received_at, lot_id)
),
sent AS (
    -- Each dispatch as the range of units it takes, in dispatch order.
    SELECT dispatch_id, item_code, quantity,
           SUM(quantity) OVER w - quantity AS from_unit,
           SUM(quantity) OVER w AS to_unit
    FROM stock_dispatches
    WINDOW w AS (PARTITION BY item_code ORDER BY dispatched_at, dispatch_id)
)
SELECT s.dispatch_id,
       s.item_code,
       s.quantity,
       COUNT(*) AS lots_used,
       SUM((LEAST(s.to_unit, l.to_unit) - GREATEST(s.from_unit, l.from_unit)) * l.unit_cost) AS fifo_cost
FROM sent AS s
JOIN lots AS l
  ON l.item_code = s.item_code
 AND l.from_unit < s.to_unit     -- the two ranges share at least one unit
 AND s.from_unit < l.to_unit
GROUP BY s.dispatch_id, s.item_code, s.quantity;

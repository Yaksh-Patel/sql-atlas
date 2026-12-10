-- No window functions: each lot's and each dispatch's starting unit is the sum of the quantities strictly before it, found with a correlated subquery that compares (time, id) as a row.
WITH lots AS (
    SELECT l.lot_id, l.item_code, l.unit_cost, b.before AS from_unit, b.before + l.quantity AS to_unit
    FROM stock_lots AS l
    CROSS JOIN LATERAL (
        SELECT COALESCE(SUM(o.quantity), 0) AS before
        FROM stock_lots AS o
        WHERE o.item_code = l.item_code
          AND (o.received_at, o.lot_id) < (l.received_at, l.lot_id)
    ) AS b
),
sent AS (
    SELECT d.dispatch_id, d.item_code, d.quantity, b.before AS from_unit, b.before + d.quantity AS to_unit
    FROM stock_dispatches AS d
    CROSS JOIN LATERAL (
        SELECT COALESCE(SUM(o.quantity), 0) AS before
        FROM stock_dispatches AS o
        WHERE o.item_code = d.item_code
          AND (o.dispatched_at, o.dispatch_id) < (d.dispatched_at, d.dispatch_id)
    ) AS b
)
SELECT s.dispatch_id, s.item_code, s.quantity,
       COUNT(*) AS lots_used,
       SUM((LEAST(s.to_unit, l.to_unit) - GREATEST(s.from_unit, l.from_unit)) * l.unit_cost) AS fifo_cost
FROM sent AS s
JOIN lots AS l
  ON l.item_code = s.item_code
 AND l.from_unit < s.to_unit
 AND s.from_unit < l.to_unit
GROUP BY s.dispatch_id, s.item_code, s.quantity;

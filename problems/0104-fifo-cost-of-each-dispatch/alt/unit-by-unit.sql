-- Unit by unit: generate_series gives every unit received and every unit dispatched its place in the item's queue, the n-th unit out is matched to the n-th unit in, and the matches are added up per dispatch.
WITH units_in AS (
    SELECT l.item_code, l.lot_id, l.unit_cost,
           ROW_NUMBER() OVER (PARTITION BY l.item_code ORDER BY l.received_at, l.lot_id, g.n) AS pos
    FROM stock_lots AS l
    CROSS JOIN LATERAL generate_series(1, l.quantity) AS g(n)
),
units_out AS (
    SELECT d.item_code, d.dispatch_id, d.quantity,
           ROW_NUMBER() OVER (PARTITION BY d.item_code ORDER BY d.dispatched_at, d.dispatch_id, g.n) AS pos
    FROM stock_dispatches AS d
    CROSS JOIN LATERAL generate_series(1, d.quantity) AS g(n)
)
SELECT o.dispatch_id, o.item_code, o.quantity,
       COUNT(DISTINCT i.lot_id) AS lots_used,
       SUM(i.unit_cost) AS fifo_cost
FROM units_out AS o
JOIN units_in AS i ON i.item_code = o.item_code AND i.pos = o.pos
GROUP BY o.dispatch_id, o.item_code, o.quantity;

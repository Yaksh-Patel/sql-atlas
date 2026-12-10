-- Walks the queue and skips a parcel that doesn't fit but keeps going, so lighter parcels further back jump the queue and fill the gap.
WITH RECURSIVE q AS (
    SELECT depot_id, parcel_id, weight_kg,
           ROW_NUMBER() OVER (PARTITION BY depot_id ORDER BY queued_at, parcel_id) AS pos
    FROM loading_queue
),
walk AS (
    SELECT depot_id, pos, parcel_id, weight_kg,
           weight_kg::numeric AS load_kg, true AS taken
    FROM q
    WHERE pos = 1
    UNION ALL
    SELECT q.depot_id, q.pos, q.parcel_id, q.weight_kg,
           CASE WHEN w.load_kg + q.weight_kg <= 150 THEN w.load_kg + q.weight_kg ELSE w.load_kg END,
           w.load_kg + q.weight_kg <= 150
    FROM walk w
    JOIN q ON q.depot_id = w.depot_id AND q.pos = w.pos + 1
)
SELECT depot_id, parcel_id, weight_kg, load_kg AS loaded_kg
FROM walk
WHERE taken
ORDER BY depot_id, pos;

-- Sums each parcel's depot queue up to and including it with a correlated subquery, comparing (queued_at, parcel_id) as a row so ties on the time go by parcel id.
SELECT q.depot_id,
       q.parcel_id,
       q.weight_kg,
       t.loaded_kg
FROM loading_queue q
CROSS JOIN LATERAL (
    SELECT SUM(o.weight_kg) AS loaded_kg
    FROM loading_queue o
    WHERE o.depot_id = q.depot_id
      AND (o.queued_at, o.parcel_id) <= (q.queued_at, q.parcel_id)
) t
WHERE t.loaded_kg <= 150
ORDER BY q.depot_id, q.queued_at, q.parcel_id;

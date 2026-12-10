-- No PARTITION BY depot_id: one running total across all depots, so every depot after the first starts with the others' weight on board.
WITH loaded AS (
    SELECT depot_id, parcel_id, queued_at, weight_kg,
           SUM(weight_kg) OVER (ORDER BY queued_at, parcel_id) AS loaded_kg
    FROM loading_queue
)
SELECT depot_id, parcel_id, weight_kg, loaded_kg
FROM loaded
WHERE loaded_kg <= 150
ORDER BY depot_id, queued_at, parcel_id;

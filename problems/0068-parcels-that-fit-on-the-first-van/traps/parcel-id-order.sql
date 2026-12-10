-- Runs the total in parcel_id order instead of queue order, so the van is loaded in the order the labels were printed.
WITH loaded AS (
    SELECT depot_id, parcel_id, queued_at, weight_kg,
           SUM(weight_kg) OVER (PARTITION BY depot_id ORDER BY parcel_id) AS loaded_kg
    FROM loading_queue
)
SELECT depot_id, parcel_id, weight_kg, loaded_kg
FROM loaded
WHERE loaded_kg <= 150
ORDER BY depot_id, queued_at, parcel_id;

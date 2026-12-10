-- Orders the window by queued_at alone: the default RANGE frame adds every parcel queued at the same moment in one step, so tied parcels share a total and go on or stay off together.
WITH loaded AS (
    SELECT depot_id, parcel_id, queued_at, weight_kg,
           SUM(weight_kg) OVER (PARTITION BY depot_id ORDER BY queued_at) AS loaded_kg
    FROM loading_queue
)
SELECT depot_id, parcel_id, weight_kg, loaded_kg
FROM loaded
WHERE loaded_kg <= 150
ORDER BY depot_id, queued_at, parcel_id;

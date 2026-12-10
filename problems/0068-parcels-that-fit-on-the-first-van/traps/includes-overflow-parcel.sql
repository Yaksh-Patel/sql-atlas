-- Loads while the van is under 150 kg before each parcel (total minus this parcel < 150), so the parcel that takes it over the limit goes on too.
WITH loaded AS (
    SELECT depot_id, parcel_id, queued_at, weight_kg,
           SUM(weight_kg) OVER (PARTITION BY depot_id ORDER BY queued_at, parcel_id) AS loaded_kg
    FROM loading_queue
)
SELECT depot_id, parcel_id, weight_kg, loaded_kg
FROM loaded
WHERE loaded_kg - weight_kg < 150
ORDER BY depot_id, queued_at, parcel_id;

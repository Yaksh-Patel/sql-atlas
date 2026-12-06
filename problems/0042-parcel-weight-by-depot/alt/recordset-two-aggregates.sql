-- jsonb_to_recordset turns the parcels into typed columns; shipments and parcels are counted in separate CTEs and joined to depots.
WITH shipment_counts AS (
    SELECT origin_depot_id, COUNT(*) AS shipments
    FROM shipments
    GROUP BY origin_depot_id
),
parcel_stats AS (
    SELECT s.origin_depot_id,
           COUNT(*)                         AS parcels,
           SUM(p.weight_kg)                 AS total_weight_kg,
           MAX(p.weight_kg)                 AS heaviest_parcel_kg,
           COUNT(*) FILTER (WHERE p.fragile) AS fragile_parcels
    FROM shipments s
    CROSS JOIN LATERAL jsonb_to_recordset(s.parcels) AS p(weight_kg numeric, fragile boolean)
    GROUP BY s.origin_depot_id
)
SELECT d.depot_id,
       d.name                               AS depot_name,
       COALESCE(sc.shipments, 0)            AS shipments,
       COALESCE(ps.parcels, 0)              AS parcels,
       COALESCE(ps.total_weight_kg, 0)      AS total_weight_kg,
       ps.heaviest_parcel_kg,
       COALESCE(ps.fragile_parcels, 0)      AS fragile_parcels
FROM depots d
LEFT JOIN shipment_counts sc ON sc.origin_depot_id = d.depot_id
LEFT JOIN parcel_stats ps ON ps.origin_depot_id = d.depot_id;

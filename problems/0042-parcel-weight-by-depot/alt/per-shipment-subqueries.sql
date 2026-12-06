-- One row per shipment first (jsonb_array_length and scalar subqueries over its parcels), then add the shipments up per depot.
WITH per_shipment AS (
    SELECT s.shipment_id,
           s.origin_depot_id,
           jsonb_array_length(s.parcels) AS parcels,
           (SELECT SUM((e->>'weight_kg')::numeric) FROM jsonb_array_elements(s.parcels) e) AS weight_kg,
           (SELECT MAX((e->>'weight_kg')::numeric) FROM jsonb_array_elements(s.parcels) e) AS heaviest_kg,
           (SELECT COUNT(*) FROM jsonb_array_elements(s.parcels) e
            WHERE (e->>'fragile')::boolean) AS fragile
    FROM shipments s
)
SELECT d.depot_id,
       d.name                           AS depot_name,
       COUNT(ps.shipment_id)            AS shipments,
       COALESCE(SUM(ps.parcels), 0)     AS parcels,
       COALESCE(SUM(ps.weight_kg), 0)   AS total_weight_kg,
       MAX(ps.heaviest_kg)              AS heaviest_parcel_kg,
       COALESCE(SUM(ps.fragile), 0)     AS fragile_parcels
FROM depots d
LEFT JOIN per_shipment ps ON ps.origin_depot_id = d.depot_id
GROUP BY d.depot_id, d.name;

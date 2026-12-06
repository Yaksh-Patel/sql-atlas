-- CROSS JOIN LATERAL drops a shipment whose parcels array is empty, and a depot with no shipments (the function gets NULL and returns no rows).
SELECT d.depot_id,
       d.name                                              AS depot_name,
       COUNT(DISTINCT s.shipment_id)                       AS shipments,
       COUNT(p.parcel)                                     AS parcels,
       COALESCE(SUM((p.parcel->>'weight_kg')::numeric), 0) AS total_weight_kg,
       MAX((p.parcel->>'weight_kg')::numeric)              AS heaviest_parcel_kg,
       COUNT(*) FILTER (WHERE (p.parcel->>'fragile')::boolean) AS fragile_parcels
FROM depots d
LEFT JOIN shipments s ON s.origin_depot_id = d.depot_id
CROSS JOIN LATERAL jsonb_array_elements(s.parcels) AS p(parcel)
GROUP BY d.depot_id, d.name;

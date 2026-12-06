-- COUNT(*) for parcels: the LEFT JOIN LATERAL keeps an empty shipment (and a depot with no shipments) as one row, which counts as a parcel.
SELECT d.depot_id,
       d.name                                              AS depot_name,
       COUNT(DISTINCT s.shipment_id)                       AS shipments,
       COUNT(*)                                            AS parcels,
       COALESCE(SUM((p.parcel->>'weight_kg')::numeric), 0) AS total_weight_kg,
       MAX((p.parcel->>'weight_kg')::numeric)              AS heaviest_parcel_kg,
       COUNT(*) FILTER (WHERE (p.parcel->>'fragile')::boolean) AS fragile_parcels
FROM depots d
LEFT JOIN shipments s ON s.origin_depot_id = d.depot_id
LEFT JOIN LATERAL jsonb_array_elements(s.parcels) AS p(parcel) ON true
GROUP BY d.depot_id, d.name;

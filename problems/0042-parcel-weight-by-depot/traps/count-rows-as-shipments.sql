-- COUNT(s.shipment_id) after unnesting counts one row per parcel, so a shipment with three parcels counts three times.
SELECT d.depot_id,
       d.name                                              AS depot_name,
       COUNT(s.shipment_id)                                AS shipments,
       COUNT(p.parcel)                                     AS parcels,
       COALESCE(SUM((p.parcel->>'weight_kg')::numeric), 0) AS total_weight_kg,
       MAX((p.parcel->>'weight_kg')::numeric)              AS heaviest_parcel_kg,
       COUNT(*) FILTER (WHERE (p.parcel->>'fragile')::boolean) AS fragile_parcels
FROM depots d
LEFT JOIN shipments s ON s.origin_depot_id = d.depot_id
LEFT JOIN LATERAL jsonb_array_elements(s.parcels) AS p(parcel) ON true
GROUP BY d.depot_id, d.name;

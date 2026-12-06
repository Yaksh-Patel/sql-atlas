-- SUM without COALESCE: a depot with no weighed parcel (none at all, or only unweighed ones) gets a NULL total instead of 0.
SELECT d.depot_id,
       d.name                                              AS depot_name,
       COUNT(DISTINCT s.shipment_id)                       AS shipments,
       COUNT(p.parcel)                                     AS parcels,
       SUM((p.parcel->>'weight_kg')::numeric)              AS total_weight_kg,
       MAX((p.parcel->>'weight_kg')::numeric)              AS heaviest_parcel_kg,
       COUNT(*) FILTER (WHERE (p.parcel->>'fragile')::boolean) AS fragile_parcels
FROM depots d
LEFT JOIN shipments s ON s.origin_depot_id = d.depot_id
LEFT JOIN LATERAL jsonb_array_elements(s.parcels) AS p(parcel) ON true
GROUP BY d.depot_id, d.name;

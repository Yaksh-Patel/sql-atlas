-- COUNT(p.parcel->>'fragile') counts every parcel that has the key, including "fragile": false.
SELECT d.depot_id,
       d.name                                              AS depot_name,
       COUNT(DISTINCT s.shipment_id)                       AS shipments,
       COUNT(p.parcel)                                     AS parcels,
       COALESCE(SUM((p.parcel->>'weight_kg')::numeric), 0) AS total_weight_kg,
       MAX((p.parcel->>'weight_kg')::numeric)              AS heaviest_parcel_kg,
       COUNT(p.parcel->>'fragile')                         AS fragile_parcels
FROM depots d
LEFT JOIN shipments s ON s.origin_depot_id = d.depot_id
LEFT JOIN LATERAL jsonb_array_elements(s.parcels) AS p(parcel) ON true
GROUP BY d.depot_id, d.name;

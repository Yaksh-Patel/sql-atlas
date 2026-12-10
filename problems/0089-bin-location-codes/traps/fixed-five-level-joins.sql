-- Joins bin to shelf to aisle to zone to warehouse with four self-joins, assuming every level is there, so floor bins and bins in a warehouse with no zones are lost.
SELECT b.node_id,
       'WH' || w.num || '-Z' || z.num || '-A' || lpad(a.num::text, 2, '0')
           || '-S' || s.num || '-B' || lpad(b.num::text, 2, '0') AS location_code
FROM storage_nodes b
JOIN storage_nodes s ON s.node_id = b.parent_id
JOIN storage_nodes a ON a.node_id = s.parent_id
JOIN storage_nodes z ON z.node_id = a.parent_id
JOIN storage_nodes w ON w.node_id = z.parent_id
WHERE b.kind = 'bin';

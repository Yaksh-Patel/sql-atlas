-- Climbs up from each bin, putting each parent's piece in front, and keeps only climbs that end at a warehouse (parent_id NULL); orphaned climbs stop short and are dropped.
WITH RECURSIVE up AS (
    SELECT node_id AS bin_id, parent_id, kind,
           'B' || lpad(num::text, 2, '0') AS code
    FROM storage_nodes
    WHERE kind = 'bin'
    UNION ALL
    SELECT u.bin_id, n.parent_id, n.kind,
           CASE n.kind
               WHEN 'warehouse' THEN 'WH' || n.num
               WHEN 'zone'      THEN 'Z' || n.num
               WHEN 'aisle'     THEN 'A' || lpad(n.num::text, 2, '0')
               WHEN 'shelf'     THEN 'S' || n.num
           END || '-' || u.code
    FROM up u
    JOIN storage_nodes n ON n.node_id = u.parent_id
)
SELECT bin_id AS node_id, code AS location_code
FROM up
WHERE kind = 'warehouse';

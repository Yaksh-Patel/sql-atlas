-- Climbs up from each bin and keeps its longest path, without checking that the climb ended at a warehouse, so an orphaned bin gets a partial code.
WITH RECURSIVE up AS (
    SELECT node_id AS bin_id, parent_id, 1 AS steps,
           'B' || lpad(num::text, 2, '0') AS code
    FROM storage_nodes
    WHERE kind = 'bin'
    UNION ALL
    SELECT u.bin_id, n.parent_id, u.steps + 1,
           CASE n.kind
               WHEN 'warehouse' THEN 'WH' || n.num
               WHEN 'zone'      THEN 'Z' || n.num
               WHEN 'aisle'     THEN 'A' || lpad(n.num::text, 2, '0')
               WHEN 'shelf'     THEN 'S' || n.num
           END || '-' || u.code
    FROM up u
    JOIN storage_nodes n ON n.node_id = u.parent_id
)
SELECT DISTINCT ON (bin_id) bin_id AS node_id, code AS location_code
FROM up
ORDER BY bin_id, steps DESC;

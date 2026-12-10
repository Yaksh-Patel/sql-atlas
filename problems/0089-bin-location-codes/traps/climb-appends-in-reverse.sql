-- Climbs up from each bin and adds each parent's piece to the end of the code, so it comes out bin first: B12-S3-A07-Z2-WH1.
WITH RECURSIVE up AS (
    SELECT node_id AS bin_id, parent_id,
           'B' || lpad(num::text, 2, '0') AS code
    FROM storage_nodes
    WHERE kind = 'bin'
    UNION ALL
    SELECT u.bin_id, n.parent_id,
           u.code || '-' || CASE n.kind
                                WHEN 'warehouse' THEN 'WH' || n.num
                                WHEN 'zone'      THEN 'Z' || n.num
                                WHEN 'aisle'     THEN 'A' || lpad(n.num::text, 2, '0')
                                WHEN 'shelf'     THEN 'S' || n.num
                            END
    FROM up u
    JOIN storage_nodes n ON n.node_id = u.parent_id
)
SELECT bin_id AS node_id, code AS location_code
FROM up
WHERE parent_id IS NULL;

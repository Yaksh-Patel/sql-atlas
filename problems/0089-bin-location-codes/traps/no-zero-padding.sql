-- Appends the number as it is, so aisle 7 and bin 4 print as A7 and B4 instead of A07 and B04.
WITH RECURSIVE paths AS (
    SELECT node_id, kind, 'WH' || num AS code
    FROM storage_nodes
    WHERE parent_id IS NULL
    UNION ALL
    SELECT c.node_id, c.kind,
           p.code || '-' || CASE c.kind
                                WHEN 'zone'  THEN 'Z'
                                WHEN 'aisle' THEN 'A'
                                WHEN 'shelf' THEN 'S'
                                WHEN 'bin'   THEN 'B'
                            END || c.num
    FROM storage_nodes c
    JOIN paths p ON c.parent_id = p.node_id
)
SELECT node_id, code AS location_code
FROM paths
WHERE kind = 'bin';

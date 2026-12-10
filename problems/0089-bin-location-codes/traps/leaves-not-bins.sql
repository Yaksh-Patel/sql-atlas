-- Keeps the leaves of the tree (nodes with no children) instead of the bins, so an empty shelf, aisle or zone gets a code too.
WITH RECURSIVE paths AS (
    SELECT node_id, kind, 'WH' || num AS code
    FROM storage_nodes
    WHERE parent_id IS NULL
    UNION ALL
    SELECT c.node_id, c.kind,
           p.code || '-' || CASE c.kind
                                WHEN 'zone'  THEN 'Z' || c.num
                                WHEN 'aisle' THEN 'A' || lpad(c.num::text, 2, '0')
                                WHEN 'shelf' THEN 'S' || c.num
                                WHEN 'bin'   THEN 'B' || lpad(c.num::text, 2, '0')
                            END
    FROM storage_nodes c
    JOIN paths p ON c.parent_id = p.node_id
)
SELECT p.node_id, p.code AS location_code
FROM paths p
WHERE NOT EXISTS (SELECT 1 FROM storage_nodes c WHERE c.parent_id = p.node_id);

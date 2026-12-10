-- Formats every node's piece once (to_char with FM00 for the two-digit kinds), carries the pieces down as an array, and joins it with array_to_string at the end.
WITH RECURSIVE pieces AS (
    SELECT node_id, parent_id, kind,
           CASE kind
               WHEN 'warehouse' THEN 'WH' || num
               WHEN 'zone'      THEN 'Z' || num
               WHEN 'aisle'     THEN 'A' || to_char(num, 'FM00')
               WHEN 'shelf'     THEN 'S' || num
               WHEN 'bin'       THEN 'B' || to_char(num, 'FM00')
           END AS piece
    FROM storage_nodes
),
paths AS (
    SELECT node_id, kind, ARRAY[piece] AS path
    FROM pieces
    WHERE parent_id IS NULL
    UNION ALL
    SELECT c.node_id, c.kind, p.path || c.piece
    FROM pieces c
    JOIN paths p ON c.parent_id = p.node_id
)
SELECT node_id, array_to_string(path, '-') AS location_code
FROM paths
WHERE kind = 'bin';

-- name: One- and two-digit numbers
-- checks: Aisles 3 and 12 become A03 and A12 and bins 7 and 45 become B07 and B45, while shelf 10 stays S10 and zone 4 stays Z4.
INSERT INTO storage_nodes VALUES
    (401, NULL, 'warehouse', 8),
    (402, 401,  'zone',      4),
    (403, 402,  'aisle',     3),
    (404, 403,  'shelf',     10),
    (405, 404,  'bin',       7),
    (406, 404,  'bin',       45),
    (407, 402,  'aisle',     12),
    (408, 407,  'shelf',     2),
    (409, 408,  'bin',       99);

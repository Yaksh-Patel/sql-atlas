-- name: Edges of the months
-- checks: Posts at 00:00:00 on 1 October and late on 31 October are October's; one at 23:59:59 on 30 September isn't. A post late on 30 November rules a member out; one at 00:00:00 on 1 December doesn't. BETWEEN with the last date misses the late ones.
INSERT INTO users VALUES
    (4101, 'allotment_amy', 'active'),
    (4102, 'knit_natter',   'active'),
    (4103, 'seedling_sol',  'active'),
    (4104, 'fern_gully',    'active'),
    (4105, 'trellis_tia',   'active'),
    (4106, 'mosaic_mae',    'active');
INSERT INTO posts VALUES
    (601001, 4101, '2025-10-01 00:00:00'),
    (601002, 4101, '2025-09-30 23:59:59'),
    (601003, 4102, '2025-10-31 23:59:59'),
    (601004, 4102, '2025-10-31 12:00:00'),
    (601005, 4103, '2025-10-14 10:00:00'),
    (601006, 4103, '2025-11-30 23:59:59'),
    (601007, 4104, '2025-10-20 08:30:00'),
    (601008, 4104, '2025-12-01 00:00:00'),
    (601009, 4105, '2025-10-31 00:00:00'),
    (601010, 4105, '2025-11-01 00:00:00'),
    (601011, 4106, '2025-10-25 16:00:00'),
    (601012, 4106, '2025-11-30 00:00:00');

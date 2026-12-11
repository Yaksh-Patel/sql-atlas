-- name: A depot with nothing on time, and two depots with one name
-- checks: A depot whose delivered shipments were all late is still listed, at 0.0%; two depots that share a name stay separate rows.
INSERT INTO depots VALUES
    (1, 'Northgate'),
    (2, 'Harbourside'),
    (3, 'Northgate');
INSERT INTO shipments VALUES
    (52000, 1, '2024-03-04', '2024-03-05 09:00:00'),
    (52001, 1, '2024-03-11', '2024-03-13 10:30:00'),
    (52002, 2, '2024-03-06', '2024-03-06 23:59:59'),
    (52003, 2, '2024-03-12', '2024-03-12 08:15:00'),
    (52004, 2, '2024-03-19', '2024-03-21 14:00:00'),
    (52005, 3, '2024-03-07', '2024-03-07 11:00:00');

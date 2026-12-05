-- name: Rates that are not whole numbers
-- checks: 2 in 3 is 66.7 and 1 in 6 is 16.7 against a network of 33.3; the gaps are 33.3 and -16.7 from the exact rates, not 33.4 and -16.6 from the rounded ones, and integer division gives 66 and 16.
INSERT INTO depots VALUES
    (1, 'Northgate'),
    (3, 'Fenwick Road');
INSERT INTO shipments VALUES
    (50200, 1, '2024-03-04', '2024-03-04 09:20:00'),
    (50201, 1, '2024-03-11', '2024-03-12 10:45:00'),
    (50202, 1, '2024-03-18', '2024-03-17 15:30:00'),
    (50203, 3, '2024-03-05', '2024-03-06 08:10:00'),
    (50204, 3, '2024-03-06', '2024-03-06 11:55:00'),
    (50205, 3, '2024-03-12', '2024-03-14 13:25:00'),
    (50206, 3, '2024-03-19', '2024-03-21 09:40:00'),
    (50207, 3, '2024-03-21', '2024-03-22 16:00:00'),
    (50208, 3, '2024-03-27', '2024-04-01 10:30:00');

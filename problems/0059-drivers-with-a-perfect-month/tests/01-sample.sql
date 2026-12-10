-- name: Sample
-- checks: The example from the statement: a perfect driver with a hand-over at 23:50 on the promised day, a driver with one shipment still out and one delivered late on 1 July, a perfect driver with exactly 5, and a driver with too few June shipments.
INSERT INTO drivers VALUES
    (101, 'Isla Brennan',   2),
    (102, 'Tomasz Webb',    2),
    (103, 'Priya Okafor',   4),
    (104, 'Callum Reyes',   4),
    (105, 'Hana Lindqvist', 5);
INSERT INTO shipments VALUES
    (50001, 101, 'standard', '2025-06-02', '2025-06-02 10:15:00'),
    (50002, 101, 'express',  '2025-06-05', '2025-06-04 16:40:00'),
    (50003, 101, 'standard', '2025-06-11', '2025-06-11 23:50:00'),
    (50004, 101, 'next_day', '2025-06-19', '2025-06-19 09:05:00'),
    (50005, 101, 'standard', '2025-06-26', '2025-06-26 13:20:00'),
    (50006, 101, 'standard', '2025-06-30', '2025-06-30 14:30:00'),
    (50007, 102, 'standard', '2025-06-03', '2025-06-03 11:00:00'),
    (50008, 102, 'express',  '2025-06-10', '2025-06-09 15:25:00'),
    (50009, 102, 'standard', '2025-06-17', '2025-06-17 08:50:00'),
    (50010, 102, 'standard', '2025-06-27', NULL),
    (50011, 102, 'next_day', '2025-06-30', '2025-07-01 07:45:00'),
    (50012, 104, 'standard', '2025-06-02', '2025-06-01 17:10:00'),
    (50013, 104, 'express',  '2025-06-06', '2025-06-06 12:40:00'),
    (50014, 104, 'standard', '2025-06-13', '2025-06-13 18:05:00'),
    (50015, 104, 'next_day', '2025-06-20', '2025-06-20 07:30:00'),
    (50016, 104, 'standard', '2025-06-24', '2025-06-24 23:15:00'),
    (50017, 103, 'standard', '2025-06-04', '2025-06-04 10:10:00'),
    (50018, 103, 'express',  '2025-06-12', '2025-06-11 14:00:00'),
    (50019, 103, 'standard', '2025-06-18', '2025-06-18 16:45:00'),
    (50020, 103, 'standard', '2025-07-01', '2025-06-30 15:20:00');

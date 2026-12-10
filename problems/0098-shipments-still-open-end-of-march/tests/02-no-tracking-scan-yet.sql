-- name: No tracking scan yet
-- checks: March shipments whose status is NULL (no scan uploaded yet) are open and listed with a NULL status, early in the month as well as late; NULL-status shipments from February or April are still left out.
INSERT INTO shipments VALUES
    (50301, 7, 'standard', '2025-03-02 18:10:00', NULL),
    (50302, 7, 'standard', '2025-03-02 18:40:00', 'delivered'),
    (50303, 8, 'express',  '2025-03-09 21:55:00', NULL),
    (50304, 8, 'next_day', '2025-03-10 07:30:00', 'out_for_delivery'),
    (50305, 1, 'standard', '2025-03-14 17:05:00', NULL),
    (50306, 2, 'standard', '2025-03-20 12:00:00', 'delivered'),
    (50307, 3, 'standard', '2025-03-27 22:15:00', NULL),
    (50308, 3, 'express',  '2025-03-29 15:45:00', 'delivered'),
    (50309, 4, 'standard', '2025-02-26 20:30:00', NULL),
    (50310, 5, 'standard', '2025-04-03 19:00:00', NULL);

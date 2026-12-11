-- name: Shipments across the month edges
-- checks: The promised date puts a shipment in June: a June promise delivered late on 1 July counts against June, a July promise delivered on 30 June doesn't count, a late May promise delivered in June doesn't spoil June, and nor does a late June 2024 promise.
INSERT INTO drivers VALUES
    (130, 'Dev Moorcroft',  2),
    (131, 'Ines Kallas',    5),
    (132, 'Bertie Langley', 8);
INSERT INTO shipments VALUES
    (50301, 130, 'standard', '2025-06-02', '2025-06-02 11:20:00'),
    (50302, 130, 'standard', '2025-06-09', '2025-06-09 14:00:00'),
    (50303, 130, 'express',  '2025-06-16', '2025-06-15 17:10:00'),
    (50304, 130, 'standard', '2025-06-20', '2025-06-20 10:40:00'),
    (50305, 130, 'standard', '2025-06-25', '2025-06-25 16:25:00'),
    (50306, 130, 'next_day', '2025-06-30', '2025-07-01 09:10:00'),
    (50307, 131, 'standard', '2025-06-04', '2025-06-04 08:30:00'),
    (50308, 131, 'standard', '2025-06-11', '2025-06-11 12:15:00'),
    (50309, 131, 'express',  '2025-06-18', '2025-06-18 15:50:00'),
    (50310, 131, 'standard', '2025-06-26', '2025-06-26 10:05:00'),
    (50311, 131, 'standard', '2025-07-01', '2025-06-30 16:45:00'),
    (50312, 132, 'standard', '2025-05-31', '2025-06-02 09:30:00'),
    (50313, 132, 'standard', '2025-06-01', '2025-06-01 00:00:00'),
    (50314, 132, 'express',  '2025-06-08', '2025-06-08 13:35:00'),
    (50315, 132, 'standard', '2025-06-15', '2025-06-14 11:00:00'),
    (50316, 132, 'standard', '2025-06-22', '2025-06-22 17:20:00'),
    (50317, 132, 'next_day', '2025-06-30', '2025-06-30 23:30:00'),
    (50318, 132, 'standard', '2024-06-10', '2024-06-12 10:00:00');

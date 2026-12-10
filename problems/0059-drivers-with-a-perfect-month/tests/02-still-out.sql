-- name: A shipment still out
-- checks: A June shipment with no delivered_at counts as late, so a driver with six on-time deliveries and one still out has no perfect month; a July shipment still out doesn't count.
INSERT INTO drivers VALUES
    (110, 'Ruth Adeyemi', 1),
    (111, 'Marek Sowa',   1),
    (112, 'Lena Holt',    3);
INSERT INTO shipments VALUES
    (50101, 110, 'standard', '2025-06-02', '2025-06-02 09:40:00'),
    (50102, 110, 'standard', '2025-06-05', '2025-06-05 15:10:00'),
    (50103, 110, 'express',  '2025-06-09', '2025-06-08 17:30:00'),
    (50104, 110, 'standard', '2025-06-16', '2025-06-16 11:55:00'),
    (50105, 110, 'next_day', '2025-06-23', '2025-06-23 08:20:00'),
    (50106, 110, 'standard', '2025-06-25', '2025-06-25 13:45:00'),
    (50107, 110, 'standard', '2025-06-28', NULL),
    (50108, 111, 'standard', '2025-06-03', '2025-06-03 10:05:00'),
    (50109, 111, 'express',  '2025-06-11', '2025-06-11 14:25:00'),
    (50110, 111, 'standard', '2025-06-18', '2025-06-17 16:00:00'),
    (50111, 111, 'standard', '2025-06-24', '2025-06-24 12:35:00'),
    (50112, 111, 'next_day', '2025-06-30', '2025-06-30 19:50:00'),
    (50113, 112, 'standard', '2025-06-04', '2025-06-04 08:45:00'),
    (50114, 112, 'standard', '2025-06-12', '2025-06-12 11:30:00'),
    (50115, 112, 'express',  '2025-06-19', '2025-06-19 15:05:00'),
    (50116, 112, 'standard', '2025-06-26', '2025-06-25 18:40:00'),
    (50117, 112, 'standard', '2025-06-29', '2025-06-29 10:10:00'),
    (50118, 112, 'standard', '2025-07-08', NULL);

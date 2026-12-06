-- name: Several separators in one number
-- checks: Every number has two or more separators, and the copies use different ones: all of them have to go, not just the first, before the copies match.
INSERT INTO phone_verifications VALUES
    (810301, 4041, '07700 900 350',    '2024-01-28 10:44:51'),
    (810302, 4042, '07700-900-350',    '2024-02-11 13:20:07'),
    (810303, 4043, '07700.900.350',    '2024-03-09 09:58:36'),
    (810304, 4044, '0113 496 0221',    '2024-04-20 17:31:22'),
    (810305, 4045, '0113-496-0221',    '2024-05-14 08:46:13'),
    (810306, 4046, '+44 7700 900 777', '2024-06-03 20:15:58'),
    (810307, 4047, '+44-7700-900-777', '2024-07-25 06:37:40'),
    (810308, 4048, '020 7946 0640',    '2024-08-08 15:02:29');

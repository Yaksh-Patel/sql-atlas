-- name: Late deliveries in the evening
-- checks: A delivery late in the evening is still counted in whole calendar days, not rounded up from elapsed hours.
INSERT INTO shipments VALUES
    (50300, '2023-10-02', '2023-10-03 18:30:00'),
    (50301, '2023-10-02', '2023-10-04 21:15:00'),
    (50302, '2023-10-03', '2023-10-03 20:00:00'),
    (50303, '2023-10-04', '2023-10-05 12:00:01'),
    (50304, '2023-10-05', '2023-10-05 16:40:00');

-- name: Same account, number typed again
-- checks: An account that confirmed one number several times, in different shapes or exactly the same, is one account: such a number is not shared, and a shared number counts accounts, not rows.
INSERT INTO phone_verifications VALUES
    (810101, 4021, '07700 900 274',   '2024-02-03 08:14:20'),
    (810102, 4021, '07700900274',     '2024-05-21 19:47:03'),
    (810103, 4021, '+447700900274',   '2025-01-10 07:30:45'),
    (810104, 4022, '0161 496 0802',   '2024-03-12 12:05:11'),
    (810105, 4022, '(0161) 496 0802', '2024-11-28 16:22:39'),
    (810106, 4023, '0161-496-0802',   '2024-04-07 10:58:02'),
    (810107, 4024, '020 7946 0091',   '2024-06-15 21:13:57'),
    (810108, 4024, '020 7946 0091',   '2024-06-15 21:14:31'),
    (810109, 4025, '07700 900 703',   '2024-08-30 14:41:16');

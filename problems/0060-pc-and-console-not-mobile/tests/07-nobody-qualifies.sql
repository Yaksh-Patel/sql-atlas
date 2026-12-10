-- name: Nobody qualifies
-- checks: Everyone who played on PC and console also played on mobile, and the rest used one platform: the answer is empty, not the PC-only or console-only players.
INSERT INTO players VALUES
    (3601, 'hollyrue'),
    (3602, 'stoatling'),
    (3603, 'emberquay'),
    (3604, 'pinnacle_v');

INSERT INTO sessions VALUES
    (56001, 3601, 'pc',      '2025-07-08 19:45:00', '2025-07-08 21:00:00'),
    (56002, 3601, 'console', '2025-07-09 20:30:00', '2025-07-09 21:40:00'),
    (56003, 3601, 'mobile',  '2025-07-10 12:00:00', '2025-07-10 12:25:00'),
    (56004, 3602, 'pc',      '2025-08-18 18:10:00', '2025-08-18 19:30:00'),
    (56005, 3603, 'console', '2025-09-09 21:00:00', '2025-09-09 22:45:00'),
    (56006, 3603, 'console', '2025-09-10 21:05:00', '2025-09-10 22:15:00'),
    (56007, 3604, 'mobile',  '2025-07-27 08:40:00', '2025-07-27 09:00:00'),
    (56008, 3604, 'pc',      '2025-07-28 19:00:00', '2025-07-28 20:20:00'),
    (56009, 3604, 'console', '2025-07-29 19:30:00', '2025-07-29 20:55:00');

-- name: Two visits on one day
-- checks: Two visits on the same day are two visits 0 days apart: a patient whose only two visits share a day qualifies with 2 visits, one with a same-day pair then 30 days has 3, and two visits at the very same moment count twice, even as a patient's last two visits. A same-day pair doesn't hide a 33-day gap.
INSERT INTO appointments VALUES
    (6401, 1501, 150, 'completed', '2025-02-12 09:00:00'),
    (6402, 1501, 151, 'completed', '2025-02-12 10:30:00'),
    (6403, 1502, 150, 'completed', '2025-02-12 09:30:00'),
    (6404, 1502, 152, 'completed', '2025-02-12 14:00:00'),
    (6405, 1502, 152, 'completed', '2025-03-14 09:00:00'),
    (6406, 1503, 151, 'completed', '2025-02-12 11:00:00'),
    (6407, 1503, 151, 'completed', '2025-02-20 11:00:00'),
    (6408, 1503, 152, 'completed', '2025-02-20 15:15:00'),
    (6409, 1503, 151, 'completed', '2025-03-25 11:00:00'),
    (6410, 1504, 150, 'completed', '2025-02-17 13:00:00'),
    (6411, 1504, 151, 'completed', '2025-02-17 13:00:00'),
    (6412, 1504, 150, 'completed', '2025-02-27 13:00:00'),
    (6413, 1505, 152, 'completed', '2025-03-03 09:00:00'),
    (6415, 1505, 150, 'completed', '2025-03-20 10:00:00'),
    (6414, 1505, 151, 'completed', '2025-03-20 10:00:00');

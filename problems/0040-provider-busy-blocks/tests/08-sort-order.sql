-- name: Sort order across days
-- checks: One row per provider per day, never merged across days (same times on consecutive days, across New Year), sorted by provider_id then day although inserted in reverse.
INSERT INTO appointments VALUES
    (5711, 1811, 121, 'completed', '2025-01-02 09:00:00', 30),
    (5710, 1810, 121, 'completed', '2024-12-31 16:00:00', 45),
    (5709, 1809, 121, 'completed', '2024-12-31 09:00:00', 30),
    (5708, 1808, 118, 'completed', '2025-01-01 10:00:00', 15),
    (5707, 1807, 118, 'completed', '2024-12-31 10:30:00', 30),
    (5706, 1806, 118, 'completed', '2024-12-31 10:00:00', 30),
    (5705, 1805, 118, 'completed', '2024-12-30 10:00:00', 60),
    (5704, 1804, 116, 'completed', '2024-12-31 20:00:00', 60),
    (5703, 1803, 116, 'completed', '2024-12-31 13:00:00', 15),
    (5702, 1802, 116, 'completed', '2024-12-31 12:00:00', 30),
    (5701, 1801, 116, 'completed', '2024-12-30 20:00:00', 60);

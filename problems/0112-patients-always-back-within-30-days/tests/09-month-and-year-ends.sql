-- name: Month and year ends
-- checks: 15 December to 14 January is 30 days (in) and 20 December to 20 January is 31 (out); 31 January to 2 March 2025 and 1 February to 2 March 2024 (a leap year) are 30 days (in); 15 January to 15 February is 31 days (out) though it is one calendar month; 10 December 2024 to 20 January 2025 is 41 days (out).
INSERT INTO appointments VALUES
    (6601, 1801, 180, 'completed', '2024-12-15 09:00:00'),
    (6602, 1801, 180, 'completed', '2025-01-14 09:00:00'),
    (6603, 1802, 181, 'completed', '2024-12-20 10:00:00'),
    (6604, 1802, 181, 'completed', '2025-01-20 10:00:00'),
    (6605, 1803, 182, 'completed', '2025-01-31 11:00:00'),
    (6606, 1803, 182, 'completed', '2025-03-02 11:00:00'),
    (6607, 1804, 180, 'completed', '2024-02-01 12:00:00'),
    (6608, 1804, 180, 'completed', '2024-03-02 12:00:00'),
    (6609, 1805, 181, 'completed', '2025-01-15 13:00:00'),
    (6610, 1805, 181, 'completed', '2025-02-15 13:00:00'),
    (6611, 1806, 182, 'completed', '2024-12-10 14:00:00'),
    (6612, 1806, 182, 'completed', '2025-01-20 14:00:00'),
    (6613, 1807, 180, 'completed', '2024-11-30 15:00:00'),
    (6614, 1807, 180, 'completed', '2024-12-30 15:00:00'),
    (6615, 1807, 180, 'completed', '2025-01-29 15:00:00');

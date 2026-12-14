-- name: Spikes in quiet months
-- checks: SGD's highest opening day (March 2024) and lowest (January 2025) are one-day spikes in months whose other days are ordinary; September 2024 has the highest average and the highest closing rate, and June 2023 the lowest average.
INSERT INTO fx_rates VALUES
    ('SGD', '2023-06-06', 1.6950, 1.6944),
    ('SGD', '2023-06-14', 1.6920, 1.6935),
    ('SGD', '2023-06-27', 1.6940, 1.6952),
    ('SGD', '2024-03-04', 1.7010, 1.7022),
    ('SGD', '2024-03-12', 1.7790, 1.7105),
    ('SGD', '2024-03-19', 1.6990, 1.7001),
    ('SGD', '2024-03-26', 1.7050, 1.7060),
    ('SGD', '2024-09-03', 1.7600, 1.7612),
    ('SGD', '2024-09-17', 1.7650, 1.7820),
    ('SGD', '2024-09-24', 1.7580, 1.7590),
    ('SGD', '2025-01-07', 1.7400, 1.7385),
    ('SGD', '2025-01-14', 1.6880, 1.7310),
    ('SGD', '2025-01-21', 1.7350, 1.7366),
    ('SGD', '2025-01-28', 1.7420, 1.7415);

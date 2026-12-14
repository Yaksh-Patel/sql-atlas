-- name: Tied highest rate
-- checks: AUD opens at its highest rate in October 2023 and again in February 2024, and CAD at its highest in September 2023, November 2024 and June 2025: the earliest day wins, not the latest, the first label alphabetically or the lowest month number. Later days go in first.
INSERT INTO fx_rates VALUES
    ('AUD', '2025-04-01', 1.9700, 1.9688),
    ('AUD', '2024-08-20', 1.8512, 1.8540),
    ('AUD', '2024-02-06', 1.9765, 1.9720),
    ('AUD', '2023-10-17', 1.9765, 1.9790),
    ('AUD', '2023-06-28', 1.9020, 1.9044),
    ('CAD', '2025-06-02', 1.7420, 1.7398),
    ('CAD', '2024-11-04', 1.7420, 1.7433),
    ('CAD', '2024-03-19', 1.6815, 1.6830),
    ('CAD', '2023-09-12', 1.7420, 1.7405),
    ('CAD', '2023-04-05', 1.7010, 1.7022);

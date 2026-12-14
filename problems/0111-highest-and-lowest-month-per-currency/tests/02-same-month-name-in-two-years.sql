-- name: Same month name in two years
-- checks: USD's highest day is in May 2024 and its lowest in May 2023 (with May 2025 also present); CHF's are in December 2023 and December 2024: the label must carry the right year.
INSERT INTO fx_rates VALUES
    ('USD', '2025-05-12', 1.2990, 1.3004),
    ('USD', '2024-05-30', 1.2850, 1.2871),
    ('USD', '2024-05-07', 1.3188, 1.3150),
    ('USD', '2024-01-10', 1.3050, 1.3062),
    ('USD', '2023-11-14', 1.2930, 1.2918),
    ('USD', '2023-05-24', 1.2790, 1.2805),
    ('USD', '2023-05-03', 1.2512, 1.2540),
    ('CHF', '2025-12-04', 0.9012, 0.9020),
    ('CHF', '2024-12-20', 0.8950, 0.8941),
    ('CHF', '2024-12-03', 0.8822, 0.8840),
    ('CHF', '2024-06-11', 0.9105, 0.9098),
    ('CHF', '2023-12-19', 0.9310, 0.9322),
    ('CHF', '2023-12-05', 0.9480, 0.9455);

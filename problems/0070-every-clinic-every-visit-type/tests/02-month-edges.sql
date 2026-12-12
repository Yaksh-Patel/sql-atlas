-- name: Edges of the month
-- checks: Visits at 07:00 on 1 March and 20:45 on 31 March count; visits on 28 February and 1 April don't, nor do visits in March 2023 or March 2024, and a cell whose only visits fall outside March 2025 shows 0.
INSERT INTO clinics VALUES
    (4, 'Riverside',  'Kestwick'),
    (5, 'Old Forge',  'Brantley');
INSERT INTO visit_types VALUES
    ('gp_checkup',        'GP check-up',          true),
    ('nutrition_consult', 'Nutrition consultation', true);
INSERT INTO appointments VALUES
    (5101, 1100, 4, 'gp_checkup',        'completed', '2025-03-01 07:00:00'),
    (5102, 1101, 4, 'gp_checkup',        'completed', '2025-03-31 20:45:00'),
    (5103, 1102, 4, 'gp_checkup',        'completed', '2025-04-01 07:00:00'),
    (5104, 1103, 4, 'nutrition_consult', 'completed', '2025-02-28 20:45:00'),
    (5105, 1104, 4, 'nutrition_consult', 'completed', '2025-04-01 07:15:00'),
    (5106, 1105, 5, 'gp_checkup',        'completed', '2025-02-28 18:30:00'),
    (5107, 1106, 5, 'gp_checkup',        'completed', '2025-03-31 07:00:00'),
    (5108, 1107, 5, 'nutrition_consult', 'completed', '2025-03-01 08:15:00'),
    (5109, 1108, 5, 'nutrition_consult', 'completed', '2025-03-15 12:00:00'),
    (5110, 1109, 5, 'nutrition_consult', 'completed', '2025-03-31 19:30:00'),
    (5111, 1110, 4, 'nutrition_consult', 'completed', '2024-03-12 10:00:00'),
    (5112, 1111, 5, 'gp_checkup',        'completed', '2023-03-20 15:30:00');

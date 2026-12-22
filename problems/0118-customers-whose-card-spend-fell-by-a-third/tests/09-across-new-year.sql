-- name: Across new year
-- checks: The latest row is in February 2025, so recent is November to January and earlier is August to October. The same months a year before don't count.
INSERT INTO customers VALUES
    (81, 'Amara Osei'),
    (82, 'Jonah Whitlock'),
    (83, 'Petra Vasik');

INSERT INTO accounts VALUES
    (5081, 81, 'credit_card'),
    (5082, 82, 'credit_card'),
    (5083, 83, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5081, 'debit', 300.00, '2024-08-01 00:00:00', 'fuel'),
    (70002, 5081, 'debit', 300.00, '2024-10-31 22:00:00', 'fuel'),
    (70003, 5081, 'debit', 150.00, '2024-11-01 08:00:00', 'fuel'),
    (70004, 5081, 'debit', 150.00, '2025-01-31 22:00:00', 'fuel'),
    (70005, 5082, 'debit', 300.00, '2024-09-09 10:00:00', 'fuel'),
    (70006, 5082, 'debit', 280.00, '2024-12-09 10:00:00', 'fuel'),
    (70007, 5082, 'debit', 800.00, '2023-09-09 10:00:00', 'fuel'),
    (70008, 5083, 'debit', 120.00, '2024-10-09 10:00:00', 'fuel'),
    (70009, 5083, 'debit', 10.00, '2024-12-31 23:30:00', 'fuel'),
    (70010, 5083, 'debit', 500.00, '2025-02-01 00:00:00', 'fuel'),
    (70011, 5082, 'debit', 40.00, '2025-02-28 10:00:00', 'fuel');

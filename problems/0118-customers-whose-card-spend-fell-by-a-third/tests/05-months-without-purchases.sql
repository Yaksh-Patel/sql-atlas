-- name: Months without purchases
-- checks: One or two months of a period have no purchases and count as 0: spend squeezed into one month, spread thinner over three, or gone for two months.
INSERT INTO customers VALUES
    (41, 'Amara Osei'),
    (42, 'Jonah Whitlock'),
    (43, 'Petra Vasik'),
    (44, 'Luis Carrasco');

INSERT INTO accounts VALUES
    (5041, 41, 'credit_card'),
    (5042, 42, 'credit_card'),
    (5043, 43, 'credit_card'),
    (5044, 44, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5041, 'debit', 600.00, '2025-02-14 10:00:00', 'travel'),
    (70002, 5041, 'debit', 200.00, '2025-05-01 10:00:00', 'travel'),
    (70003, 5041, 'debit', 200.00, '2025-06-01 10:00:00', 'travel'),
    (70004, 5041, 'debit', 200.00, '2025-07-01 10:00:00', 'travel'),
    (70005, 5042, 'debit', 300.00, '2025-02-14 10:00:00', 'dining'),
    (70006, 5042, 'debit', 300.00, '2025-03-14 10:00:00', 'dining'),
    (70007, 5042, 'debit', 300.00, '2025-04-14 10:00:00', 'dining'),
    (70008, 5042, 'debit', 300.00, '2025-06-14 10:00:00', 'dining'),
    (70009, 5043, 'debit', 100.00, '2025-02-02 10:00:00', 'fuel'),
    (70010, 5043, 'debit', 250.00, '2025-04-02 10:00:00', 'fuel'),
    (70011, 5043, 'debit', 75.25, '2025-05-02 10:00:00', 'fuel'),
    (70012, 5043, 'debit', 75.25, '2025-07-30 10:00:00', 'fuel'),
    (70013, 5044, 'debit', 90.00, '2025-03-02 10:00:00', 'fuel'),
    (70014, 5044, 'debit', 80.00, '2025-07-02 10:00:00', 'fuel'),
    (70015, NULL, 'credit', 20.00, '2025-08-03 09:00:00', NULL);

-- name: The latest row sets the months
-- checks: The latest row is an unmatched credit two months after the last card purchase, on the last day of its month; that month is still left out, and it moves both periods for everyone.
INSERT INTO customers VALUES
    (31, 'Amara Osei'),
    (32, 'Jonah Whitlock'),
    (33, 'Petra Vasik');

INSERT INTO accounts VALUES
    (5031, 31, 'credit_card'),
    (5032, 32, 'credit_card'),
    (5033, 33, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5031, 'debit', 400.00, '2024-12-05 10:00:00', 'groceries'),
    (70002, 5031, 'debit', 380.00, '2025-02-05 10:00:00', 'groceries'),
    (70003, 5031, 'debit', 100.00, '2025-04-05 10:00:00', 'groceries'),
    (70004, 5032, 'debit', 200.00, '2025-03-20 10:00:00', 'groceries'),
    (70005, 5032, 'debit', 210.00, '2025-05-20 10:00:00', 'groceries'),
    (70006, 5033, 'debit', 150.00, '2025-01-20 10:00:00', 'groceries'),
    (70007, 5033, 'debit', 140.00, '2025-02-20 10:00:00', 'groceries'),
    (70008, 5033, 'debit', 900.00, '2024-11-20 10:00:00', 'groceries'),
    (70009, 5033, 'debit', 130.00, '2025-04-20 10:00:00', 'groceries'),
    (70010, 5032, 'debit', 50.00, '2025-06-01 07:00:00', NULL),
    (70011, NULL, 'credit', 20.00, '2025-07-31 23:50:00', NULL);

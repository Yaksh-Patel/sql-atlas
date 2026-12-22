-- name: Several accounts
-- checks: Customers who moved spending between their own cards, whose two falling cards add up, and whose fall on one card is hidden by another. Two customers share a name.
INSERT INTO customers VALUES
    (71, 'Amara Osei'),
    (72, 'Jonah Whitlock'),
    (73, 'Petra Vasik'),
    (74, 'Jonah Whitlock');

INSERT INTO accounts VALUES
    (5071, 71, 'credit_card'),
    (5171, 71, 'current'),
    (5072, 72, 'credit_card'),
    (5172, 72, 'current'),
    (5073, 73, 'credit_card'),
    (5173, 73, 'credit_card'),
    (5074, 74, 'savings');

INSERT INTO transactions VALUES
    (70001, 5071, 'debit', 400.00, '2025-02-10 10:00:00', 'groceries'),
    (70002, 5171, 'debit', 390.00, '2025-05-10 10:00:00', 'groceries'),
    (70003, 5072, 'debit', 100.00, '2025-02-10 10:00:00', 'groceries'),
    (70004, 5172, 'debit', 200.00, '2025-03-10 10:00:00', 'groceries'),
    (70005, 5072, 'debit', 60.00, '2025-05-10 10:00:00', 'groceries'),
    (70006, 5172, 'debit', 100.00, '2025-06-10 10:00:00', 'groceries'),
    (70007, 5073, 'debit', 300.00, '2025-02-10 10:00:00', 'groceries'),
    (70008, 5073, 'debit', 20.00, '2025-05-10 10:00:00', 'groceries'),
    (70009, 5173, 'debit', 30.00, '2025-02-10 10:00:00', 'groceries'),
    (70010, 5173, 'debit', 330.00, '2025-05-10 10:00:00', 'groceries'),
    (70011, 5074, 'debit', 80.00, '2025-02-10 10:00:00', 'groceries'),
    (70012, 5074, 'debit', 20.00, '2025-05-10 10:00:00', 'groceries'),
    (70013, NULL, 'credit', 20.00, '2025-07-02 10:00:00', NULL);

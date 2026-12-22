-- name: Edges of the periods
-- checks: Purchases at 00:00 on the first and 23:59 on the last day of each period. The latest row is at 00:00 on 1 July, so June is the last full month.
INSERT INTO customers VALUES
    (21, 'Amara Osei'),
    (22, 'Jonah Whitlock'),
    (23, 'Petra Vasik'),
    (24, 'Luis Carrasco'),
    (25, 'Ingrid Solheim');

INSERT INTO accounts VALUES
    (5021, 21, 'credit_card'),
    (5022, 22, 'credit_card'),
    (5023, 23, 'credit_card'),
    (5024, 24, 'credit_card'),
    (5025, 25, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5021, 'debit', 100.00, '2024-12-31 23:59:00', 'health'),
    (70002, 5021, 'debit', 300.00, '2025-01-01 00:00:00', 'health'),
    (70003, 5021, 'debit', 50.00, '2025-04-01 00:00:00', 'health'),
    (70004, 5022, 'debit', 300.00, '2025-03-31 23:59:00', 'health'),
    (70005, 5022, 'debit', 120.00, '2025-06-30 23:59:00', 'health'),
    (70006, 5023, 'debit', 90.00, '2025-02-11 10:00:00', 'health'),
    (70007, 5023, 'debit', 30.00, '2025-05-11 10:00:00', 'health'),
    (70008, 5023, 'debit', 60.00, '2025-07-01 00:00:00', 'health'),
    (70009, 5024, 'debit', 500.00, '2024-12-31 23:59:00', 'health'),
    (70010, 5024, 'debit', 60.00, '2025-02-28 23:59:00', 'health'),
    (70011, 5024, 'debit', 58.00, '2025-04-01 00:00:00', 'health'),
    (70012, 5025, 'debit', 240.00, '2025-03-01 00:00:00', 'health'),
    (70013, 5025, 'debit', 150.00, '2025-06-30 12:00:00', 'health');

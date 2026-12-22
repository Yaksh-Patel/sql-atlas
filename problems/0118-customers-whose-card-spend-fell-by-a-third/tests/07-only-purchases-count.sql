-- name: Only purchases count
-- checks: Refunds neither reduce nor add to spend, and debits and credits with no category never count: each would change who qualifies.
INSERT INTO customers VALUES
    (61, 'Amara Osei'),
    (62, 'Jonah Whitlock'),
    (63, 'Petra Vasik'),
    (64, 'Luis Carrasco');

INSERT INTO accounts VALUES
    (5061, 61, 'credit_card'),
    (5062, 62, 'credit_card'),
    (5063, 63, 'current'),
    (5064, 64, 'current');

INSERT INTO transactions VALUES
    (70001, 5061, 'debit', 300.00, '2025-02-10 10:00:00', 'online_retail'),
    (70002, 5061, 'debit', 240.00, '2025-05-10 10:00:00', 'online_retail'),
    (70003, 5061, 'credit', 200.00, '2025-05-20 10:00:00', 'online_retail'),
    (70004, 5062, 'debit', 500.00, '2025-02-10 10:00:00', 'online_retail'),
    (70005, 5062, 'credit', 400.00, '2025-02-12 10:00:00', 'online_retail'),
    (70006, 5062, 'debit', 150.00, '2025-05-10 10:00:00', 'online_retail'),
    (70007, 5063, 'debit', 200.00, '2025-03-10 10:00:00', 'dining'),
    (70008, 5063, 'debit', 900.00, '2025-03-01 10:00:00', NULL),
    (70009, 5063, 'debit', 50.00, '2025-06-10 10:00:00', 'dining'),
    (70010, 5063, 'debit', 900.00, '2025-06-01 10:00:00', NULL),
    (70011, 5064, 'debit', 210.00, '2025-03-10 10:00:00', 'dining'),
    (70012, 5064, 'debit', 200.00, '2025-06-10 10:00:00', 'dining'),
    (70013, 5064, 'debit', 900.00, '2025-03-02 10:00:00', NULL),
    (70014, 5064, 'credit', 1900.00, '2025-06-28 06:00:00', NULL),
    (70015, NULL, 'credit', 20.00, '2025-07-02 10:00:00', NULL);

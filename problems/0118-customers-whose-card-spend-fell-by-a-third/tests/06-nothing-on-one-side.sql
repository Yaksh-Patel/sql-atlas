-- name: Nothing on one side
-- checks: Customers with only earlier purchases (down 100%), only recent ones, only older ones, only ones in the unfinished month, no transactions, and no account.
INSERT INTO customers VALUES
    (51, 'Amara Osei'),
    (52, 'Jonah Whitlock'),
    (53, 'Petra Vasik'),
    (54, 'Luis Carrasco'),
    (55, 'Ingrid Solheim'),
    (56, 'Femi Balogun');

INSERT INTO accounts VALUES
    (5051, 51, 'credit_card'),
    (5052, 52, 'credit_card'),
    (5053, 53, 'credit_card'),
    (5054, 54, 'credit_card'),
    (5055, 55, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5051, 'debit', 42.50, '2025-07-19 13:00:00', 'entertainment'),
    (70002, 5052, 'debit', 42.50, '2025-10-19 13:00:00', 'entertainment'),
    (70003, 5053, 'debit', 980.00, '2025-05-19 13:00:00', 'travel'),
    (70004, 5054, 'debit', 75.00, '2025-12-04 13:00:00', 'travel'),
    (70005, 5051, 'debit', 300.00, '2025-12-02 13:00:00', 'travel');

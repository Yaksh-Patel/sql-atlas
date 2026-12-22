-- name: Falls around a third
-- checks: Falls of exactly a third, a penny less, a penny more, 33.33% and 33.2% of a large total, a fall to exactly a third, a rise, and a third of a tiny total. Only a third or more counts, before rounding.
INSERT INTO customers VALUES
    (11, 'Amara Osei'),
    (12, 'Jonah Whitlock'),
    (13, 'Petra Vasik'),
    (14, 'Luis Carrasco'),
    (15, 'Ingrid Solheim'),
    (16, 'Femi Balogun'),
    (17, 'Ruby Castellan'),
    (18, 'Noor Haddad');

INSERT INTO accounts VALUES
    (5011, 11, 'credit_card'),
    (5012, 12, 'credit_card'),
    (5013, 13, 'credit_card'),
    (5014, 14, 'credit_card'),
    (5015, 15, 'credit_card'),
    (5016, 16, 'credit_card'),
    (5017, 17, 'credit_card'),
    (5018, 18, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5011, 'debit', 360.00, '2025-01-10 10:00:00', 'fuel'),
    (70002, 5011, 'debit', 240.00, '2025-04-10 10:00:00', 'fuel'),
    (70003, 5012, 'debit', 360.00, '2025-01-10 10:00:00', 'fuel'),
    (70004, 5012, 'debit', 240.01, '2025-04-10 10:00:00', 'fuel'),
    (70005, 5013, 'debit', 360.00, '2025-01-10 10:00:00', 'fuel'),
    (70006, 5013, 'debit', 239.99, '2025-04-10 10:00:00', 'fuel'),
    (70007, 5014, 'debit', 15000.00, '2025-01-10 10:00:00', 'travel'),
    (70008, 5014, 'debit', 15000.00, '2025-02-10 10:00:00', 'travel'),
    (70009, 5014, 'debit', 20000.50, '2025-04-10 10:00:00', 'travel'),
    (70010, 5015, 'debit', 10000.00, '2025-01-10 10:00:00', 'travel'),
    (70011, 5015, 'debit', 6680.00, '2025-04-10 10:00:00', 'travel'),
    (70012, 5016, 'debit', 600.00, '2025-03-10 10:00:00', 'dining'),
    (70013, 5016, 'debit', 200.00, '2025-06-10 10:00:00', 'dining'),
    (70014, 5017, 'debit', 90.00, '2025-03-10 10:00:00', 'dining'),
    (70015, 5017, 'debit', 270.00, '2025-06-10 10:00:00', 'dining'),
    (70016, 5018, 'debit', 4.50, '2025-02-03 10:00:00', 'dining'),
    (70017, 5018, 'debit', 3.00, '2025-05-03 10:00:00', 'dining'),
    (70018, NULL, 'credit', 20.00, '2025-07-15 08:00:00', NULL);

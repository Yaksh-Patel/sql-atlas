-- name: The same quarter in other years
-- checks: Contacts from July to September of 2023 and 2024 are outside the quarter: they add nothing to the count and a customer contacted only then has no row.
INSERT INTO customer_emails VALUES
    (415001, 51, '2024-07-15 10:00:00', 'statement_ready',  false),
    (415002, 51, '2025-07-15 10:00:00', 'statement_ready',  false),
    (415003, 52, '2024-09-30 21:40:00', 'payment_reminder', false),
    (415004, 53, '2023-08-19 08:05:00', 'card_expiry',      false),
    (415005, 53, '2025-08-19 08:05:00', 'card_expiry',      false);

INSERT INTO letters VALUES
    (655001, 51, '2024-08-04', 'statement'),
    (655002, 52, '2023-09-02', 'statement'),
    (655003, 53, '2025-07-21', 'rate_change'),
    (655004, 54, '2024-09-30', 'annual_summary'),
    (655005, 54, '2025-09-01', 'statement');

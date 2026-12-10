-- name: Same-day contacts
-- checks: Contacts that share a customer and a day are all counted: three letters posted together, an email and a letter on each of several days, and emails sent minutes apart.
INSERT INTO customer_emails VALUES
    (411001, 11, '2025-07-02 08:00:00', 'statement_ready',  false),
    (411002, 11, '2025-08-02 08:00:00', 'statement_ready',  false),
    (411003, 11, '2025-09-02 08:00:00', 'statement_ready',  false),
    (411004, 12, '2025-08-11 13:00:00', 'payment_reminder', false),
    (411005, 12, '2025-08-11 13:05:00', 'payment_reminder', false),
    (411006, 12, '2025-08-11 13:10:00', 'payment_reminder', false),
    (411007, 13, '2025-07-25 17:45:00', 'rate_change',      false);

INSERT INTO letters VALUES
    (651001, 11, '2025-07-02', 'statement'),
    (651002, 11, '2025-08-02', 'statement'),
    (651003, 11, '2025-09-02', 'statement'),
    (651004, 13, '2025-07-25', 'rate_change'),
    (651005, 13, '2025-07-25', 'card_expiry'),
    (651006, 13, '2025-07-25', 'annual_summary'),
    (651007, 14, '2025-09-18', 'arrears_notice');

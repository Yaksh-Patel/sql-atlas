-- name: One channel only
-- checks: Most customers were reached only by email or only by post and must still be counted; one customer had both.
INSERT INTO customer_emails VALUES
    (412001, 21, '2025-07-07 09:00:00', 'statement_ready',  false),
    (412002, 21, '2025-08-07 09:00:00', 'statement_ready',  false),
    (412003, 22, '2025-09-12 15:20:00', 'card_expiry',      false),
    (412004, 25, '2025-08-21 10:10:00', 'payment_reminder', false);

INSERT INTO letters VALUES
    (652001, 23, '2025-07-15', 'annual_summary'),
    (652002, 24, '2025-08-03', 'statement'),
    (652003, 24, '2025-09-03', 'statement'),
    (652004, 25, '2025-09-29', 'arrears_notice');

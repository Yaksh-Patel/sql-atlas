-- name: Sample
-- checks: The example from the statement: an email and a letter on the same day, two letters on the same day, two emails on the same day, customers reached by only one channel, bounced emails, and contacts just outside the quarter.
INSERT INTO customer_emails VALUES
    (410001, 1, '2025-07-03 09:15:00', 'statement_ready',  false),
    (410002, 1, '2025-08-04 09:15:00', 'statement_ready',  false),
    (410003, 2, '2025-07-10 14:00:00', 'payment_reminder', true),
    (410004, 4, '2025-07-22 11:30:00', 'rate_change',      false),
    (410005, 4, '2025-09-30 21:40:00', 'payment_reminder', false),
    (410006, 5, '2025-06-30 23:59:59', 'statement_ready',  false),
    (410007, 5, '2025-08-19 08:05:00', 'card_expiry',      false),
    (410008, 6, '2025-08-27 10:00:00', 'payment_reminder', true),
    (410009, 7, '2025-09-15 10:00:00', 'payment_reminder', false),
    (410010, 7, '2025-09-15 16:30:00', 'payment_reminder', false);

INSERT INTO letters VALUES
    (650001, 1, '2025-08-04', 'statement'),
    (650002, 2, '2025-07-14', 'arrears_notice'),
    (650003, 3, '2025-07-21', 'rate_change'),
    (650004, 3, '2025-09-02', 'statement'),
    (650005, 3, '2025-09-02', 'card_expiry'),
    (650006, 5, '2025-10-01', 'statement'),
    (650007, 6, '2025-06-12', 'annual_summary');

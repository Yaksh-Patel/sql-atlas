-- name: Bounced emails
-- checks: Bounced emails are not contacts: a customer whose only emails bounced and who got no letter has no row, and a bounced email later than every real contact doesn't set the last contact date.
INSERT INTO customer_emails VALUES
    (414001, 41, '2025-07-09 09:00:00', 'payment_reminder', true),
    (414002, 41, '2025-08-09 09:00:00', 'payment_reminder', true),
    (414003, 42, '2025-07-17 14:00:00', 'statement_ready',  false),
    (414004, 42, '2025-09-17 14:00:00', 'statement_ready',  true),
    (414005, 43, '2025-08-28 16:40:00', 'rate_change',      true),
    (414006, 44, '2025-07-30 10:15:00', 'card_expiry',      false);

INSERT INTO letters VALUES
    (654001, 43, '2025-08-05', 'rate_change'),
    (654002, 44, '2025-07-30', 'card_expiry'),
    (654003, 41, '2025-05-20', 'arrears_notice');

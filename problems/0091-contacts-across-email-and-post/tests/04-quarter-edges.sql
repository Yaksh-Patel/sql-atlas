-- name: Edges of the quarter
-- checks: Emails at 2025-07-01 00:00:00 and on the evening of 30 September count, ones at 23:59:59 on 30 June and 00:00:00 on 1 October don't; letters posted on 1 July and 30 September count, 30 June and 1 October don't.
INSERT INTO customer_emails VALUES
    (413001, 31, '2025-06-30 23:59:59', 'statement_ready',  false),
    (413002, 31, '2025-07-01 00:00:00', 'statement_ready',  false),
    (413003, 32, '2025-09-30 18:25:00', 'payment_reminder', false),
    (413004, 32, '2025-09-30 23:59:59', 'payment_reminder', false),
    (413005, 33, '2025-10-01 00:00:00', 'rate_change',      false),
    (413006, 33, '2025-08-14 12:00:00', 'rate_change',      false),
    (413007, 35, '2025-09-30 07:30:00', 'card_expiry',      false);

INSERT INTO letters VALUES
    (653001, 31, '2025-06-30', 'statement'),
    (653002, 32, '2025-07-01', 'statement'),
    (653003, 33, '2025-10-01', 'statement'),
    (653004, 34, '2025-09-30', 'annual_summary'),
    (653005, 34, '2025-10-01', 'card_expiry');

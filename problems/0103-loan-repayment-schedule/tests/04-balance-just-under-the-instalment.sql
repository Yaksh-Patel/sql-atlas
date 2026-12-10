-- name: Balance just under the instalment
-- checks: When the balance is at or under the instalment but the balance plus interest is over it, the full instalment is paid and a small last payment follows a month later.
INSERT INTO loans VALUES
    (331, 1000.00, 12.00, 1005.00, '2025-02-10'),
    (332, 2000.00,  6.00, 1005.00, '2024-07-22'),
    (333,  600.00, 18.00,  302.00, '2025-03-03');

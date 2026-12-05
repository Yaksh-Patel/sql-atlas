-- name: One big payment, then quiet days
-- checks: Quiet days count as 0, so a single payment is spread over exactly seven averages and then drops out.
INSERT INTO transactions VALUES
    (70201, 5007, 'debit',  7000.00, '2025-03-10 11:15:00', 'House deposit'),
    (70202, 5007, 'credit', 7000.00, '2025-03-09 16:00:00', 'Transfer in'),
    (70203, 5008, 'debit',   140.00, '2025-03-20 08:45:00', 'Train season ticket');

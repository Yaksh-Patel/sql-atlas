-- name: Shares that round alike
-- checks: Travel (1001.00) and dining (1000.00) both show 10.0, but travel spent more, so it comes first: the order is by spend, not by the rounded share.
INSERT INTO transactions VALUES
    (70701, 5071, 'debit', 1000.00, '2025-10-04 19:30:00', 'dining',    'The Copper Spoon'),
    (70702, 5072, 'debit', 7999.00, '2025-10-10 10:00:00', 'groceries', 'Harlow Fresh Market'),
    (70703, 5073, 'debit', 1001.00, '2025-10-12 08:15:00', 'travel',    'Bluewing Air');

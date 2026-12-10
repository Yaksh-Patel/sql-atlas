-- name: When the purchase happened
-- checks: A purchase only before the first exposure doesn't count (even one second before); one in the same second, one between two exposures, one months later, or a second purchase after an earlier one does.
INSERT INTO experiment_exposures VALUES
    (501, 41, 'upgrade_page_annual', 'control',      '2025-06-02 09:00:00'),
    (502, 42, 'upgrade_page_annual', 'control',      '2025-06-02 11:00:00'),
    (503, 43, 'upgrade_page_annual', 'annual_first', '2025-06-03 14:22:07'),
    (504, 44, 'upgrade_page_annual', 'annual_first', '2025-06-02 15:00:00'),
    (505, 44, 'upgrade_page_annual', 'annual_first', '2025-06-05 15:00:00'),
    (506, 45, 'upgrade_page_annual', 'annual_first', '2025-06-04 18:30:00'),
    (507, 46, 'upgrade_page_annual', 'control',      '2025-06-06 07:45:00'),
    (508, 47, 'upgrade_page_annual', 'control',      '2025-06-06 08:00:00'),
    (509, 41, 'upgrade_page_annual', 'control',      '2025-06-08 09:00:00');
INSERT INTO events VALUES
    (601, 41, 'upgrade_purchase', '2025-05-28 20:10:00'),
    (602, 42, 'upgrade_purchase', '2025-04-11 12:00:00'),
    (603, 42, 'upgrade_purchase', '2025-06-20 12:00:00'),
    (604, 43, 'upgrade_purchase', '2025-06-03 14:22:07'),
    (605, 44, 'upgrade_purchase', '2025-06-03 10:00:00'),
    (606, 45, 'upgrade_purchase', '2025-06-04 18:29:59'),
    (607, 46, 'upgrade_purchase', '2025-09-14 16:00:00'),
    (608, 47, 'upgrade_view',     '2025-06-06 08:00:00');

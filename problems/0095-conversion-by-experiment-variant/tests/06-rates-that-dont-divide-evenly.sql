-- name: Rates that don't divide evenly
-- checks: 3 out of 7 and 1 out of 6 must keep their decimal place (42.9 and 16.7), not be cut down to whole numbers.
INSERT INTO experiment_exposures VALUES
    (901, 61, 'upgrade_page_annual', 'control',      '2025-06-02 08:00:00'),
    (902, 62, 'upgrade_page_annual', 'control',      '2025-06-02 08:30:00'),
    (903, 63, 'upgrade_page_annual', 'control',      '2025-06-02 09:00:00'),
    (904, 64, 'upgrade_page_annual', 'control',      '2025-06-02 09:30:00'),
    (905, 65, 'upgrade_page_annual', 'control',      '2025-06-02 10:00:00'),
    (906, 66, 'upgrade_page_annual', 'control',      '2025-06-02 10:30:00'),
    (907, 67, 'upgrade_page_annual', 'control',      '2025-06-02 11:00:00'),
    (908, 71, 'upgrade_page_annual', 'annual_first', '2025-06-02 08:15:00'),
    (909, 72, 'upgrade_page_annual', 'annual_first', '2025-06-02 08:45:00'),
    (910, 73, 'upgrade_page_annual', 'annual_first', '2025-06-02 09:15:00'),
    (911, 74, 'upgrade_page_annual', 'annual_first', '2025-06-02 09:45:00'),
    (912, 75, 'upgrade_page_annual', 'annual_first', '2025-06-02 10:15:00'),
    (913, 76, 'upgrade_page_annual', 'annual_first', '2025-06-02 10:45:00');
INSERT INTO events VALUES
    (1001, 61, 'upgrade_purchase', '2025-06-02 08:10:00'),
    (1002, 64, 'upgrade_purchase', '2025-06-03 12:00:00'),
    (1003, 67, 'upgrade_purchase', '2025-06-09 17:30:00'),
    (1004, 73, 'upgrade_purchase', '2025-06-02 09:20:00'),
    (1005, 62, 'upgrade_view',     '2025-06-02 08:30:00'),
    (1006, 75, 'upgrade_view',     '2025-06-02 10:15:00');

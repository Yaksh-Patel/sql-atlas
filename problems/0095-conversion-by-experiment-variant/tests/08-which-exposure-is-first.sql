-- name: Which exposure is first
-- checks: The first exposure is the earliest exposed_at to upgrade_page_annual: not the lowest exposure_id, and not an earlier exposure to another experiment.
INSERT INTO experiment_exposures VALUES
    (1001, 91, 'upgrade_page_annual', 'control',      '2025-06-05 09:00:00'),
    (1002, 91, 'upgrade_page_annual', 'control',      '2025-06-03 09:00:00'),
    (1003, 92, 'search_bar_redesign', 'control',      '2025-06-01 08:00:00'),
    (1004, 92, 'upgrade_page_annual', 'annual_first', '2025-06-03 08:00:00'),
    (1005, 93, 'upgrade_page_annual', 'annual_first', '2025-06-03 09:00:00'),
    (1006, 94, 'upgrade_page_annual', 'control',      '2025-06-03 10:00:00');

INSERT INTO events VALUES
    (1101, 91, 'upgrade_purchase', '2025-06-04 12:00:00'),
    (1102, 92, 'upgrade_purchase', '2025-06-02 12:00:00'),
    (1103, 93, 'upgrade_purchase', '2025-06-04 12:00:00');

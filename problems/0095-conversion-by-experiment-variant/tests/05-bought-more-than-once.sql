-- name: Bought more than once
-- checks: Users who bought again after converting (Plus, then Team) are one converted user each; counting purchase rows pushes control above 100%.
INSERT INTO experiment_exposures VALUES
    (701, 51, 'upgrade_page_annual', 'control',      '2025-06-02 10:00:00'),
    (702, 52, 'upgrade_page_annual', 'control',      '2025-06-02 11:00:00'),
    (703, 53, 'upgrade_page_annual', 'control',      '2025-06-02 12:00:00'),
    (704, 54, 'upgrade_page_annual', 'annual_first', '2025-06-03 10:00:00'),
    (705, 55, 'upgrade_page_annual', 'annual_first', '2025-06-03 11:00:00'),
    (706, 56, 'upgrade_page_annual', 'annual_first', '2025-06-03 12:00:00');
INSERT INTO events VALUES
    (801, 51, 'upgrade_purchase', '2025-06-02 10:05:00'),
    (802, 51, 'upgrade_purchase', '2025-07-02 10:05:00'),
    (803, 51, 'upgrade_purchase', '2025-08-02 10:05:00'),
    (804, 52, 'upgrade_purchase', '2025-06-12 19:40:00'),
    (805, 53, 'upgrade_view',     '2025-06-02 12:00:00'),
    (806, 54, 'upgrade_purchase', '2025-06-03 10:02:00'),
    (807, 54, 'upgrade_purchase', '2025-06-21 09:00:00'),
    (808, 55, 'upgrade_view',     '2025-06-03 11:00:00'),
    (809, 56, 'app_open',         '2025-06-03 11:59:00');

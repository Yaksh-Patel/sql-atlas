-- name: Seen many times
-- checks: Users who opened the upgrade page again and again count once each; counting exposure rows inflates both the users and the conversions.
INSERT INTO experiment_exposures VALUES
    (101, 21, 'upgrade_page_annual', 'control',      '2025-06-02 08:00:00'),
    (102, 21, 'upgrade_page_annual', 'control',      '2025-06-02 08:05:13'),
    (103, 21, 'upgrade_page_annual', 'control',      '2025-06-03 19:20:00'),
    (104, 21, 'upgrade_page_annual', 'control',      '2025-06-07 12:00:41'),
    (105, 21, 'upgrade_page_annual', 'control',      '2025-06-09 21:33:02'),
    (106, 22, 'upgrade_page_annual', 'control',      '2025-06-02 09:10:00'),
    (107, 23, 'upgrade_page_annual', 'control',      '2025-06-03 10:00:00'),
    (108, 23, 'upgrade_page_annual', 'control',      '2025-06-04 10:00:00'),
    (109, 23, 'upgrade_page_annual', 'control',      '2025-06-05 10:00:00'),
    (110, 24, 'upgrade_page_annual', 'annual_first', '2025-06-02 14:45:00'),
    (111, 25, 'upgrade_page_annual', 'annual_first', '2025-06-03 07:12:00'),
    (112, 25, 'upgrade_page_annual', 'annual_first', '2025-06-04 07:15:30'),
    (113, 25, 'upgrade_page_annual', 'annual_first', '2025-06-06 22:01:00'),
    (114, 25, 'upgrade_page_annual', 'annual_first', '2025-06-08 18:18:18'),
    (115, 26, 'upgrade_page_annual', 'annual_first', '2025-06-05 11:00:00'),
    (116, 26, 'upgrade_page_annual', 'annual_first', '2025-06-05 11:02:00');
INSERT INTO events VALUES
    (201, 21, 'upgrade_purchase', '2025-06-10 08:30:00'),
    (202, 22, 'upgrade_view',     '2025-06-02 09:10:00'),
    (203, 23, 'note_edit',        '2025-06-04 10:01:00'),
    (204, 24, 'upgrade_purchase', '2025-06-02 14:47:09'),
    (205, 25, 'upgrade_purchase', '2025-06-05 09:00:00'),
    (206, 26, 'upgrade_view',     '2025-06-05 11:02:00');

-- name: Sample
-- checks: The example from the statement: a user who saw the page twice, a user seen in both variants (left out), a purchase made before the user saw the experiment, a user who bought twice, and rows from another experiment.
INSERT INTO experiment_exposures VALUES
    (1,  1, 'upgrade_page_annual', 'control',      '2025-06-02 09:14:00'),
    (2,  1, 'upgrade_page_annual', 'control',      '2025-06-03 18:40:12'),
    (3,  2, 'upgrade_page_annual', 'annual_first', '2025-06-02 10:01:30'),
    (4,  3, 'upgrade_page_annual', 'annual_first', '2025-06-02 11:22:00'),
    (5,  4, 'upgrade_page_annual', 'control',      '2025-06-02 12:05:45'),
    (6,  5, 'upgrade_page_annual', 'annual_first', '2025-06-03 08:30:00'),
    (7,  5, 'upgrade_page_annual', 'control',      '2025-06-04 21:10:09'),
    (8,  6, 'upgrade_page_annual', 'control',      '2025-06-04 07:55:00'),
    (9,  7, 'upgrade_page_annual', 'annual_first', '2025-06-04 13:00:00'),
    (10, 8, 'upgrade_page_annual', 'control',      '2025-06-05 16:47:20'),
    (11, 2, 'search_bar_redesign', 'command_bar',  '2025-06-01 08:00:00'),
    (12, 4, 'search_bar_redesign', 'control',      '2025-06-01 09:30:00'),
    (13, 9, 'search_bar_redesign', 'command_bar',  '2025-06-02 14:00:00'),
    (14, 3, 'upgrade_page_annual', 'annual_first', '2025-06-06 10:10:10');
INSERT INTO events VALUES
    (1,  1, 'upgrade_view',     '2025-06-02 09:14:00'),
    (2,  1, 'upgrade_purchase', '2025-06-03 18:42:05'),
    (3,  2, 'upgrade_purchase', '2025-06-02 10:04:51'),
    (4,  2, 'upgrade_purchase', '2025-06-30 10:05:00'),
    (5,  3, 'note_create',      '2025-06-02 11:30:00'),
    (6,  4, 'upgrade_purchase', '2025-05-20 15:00:00'),
    (7,  5, 'upgrade_purchase', '2025-06-05 09:00:00'),
    (8,  6, 'app_open',         '2025-06-04 07:54:10'),
    (9,  7, 'upgrade_purchase', '2025-06-04 13:02:10'),
    (10, 8, 'search',           '2025-06-05 16:50:00'),
    (11, 9, 'upgrade_purchase', '2025-06-03 12:00:00'),
    (12, 3, 'upgrade_view',     '2025-06-06 10:10:10');

-- name: Seen in both variants
-- checks: Users who saw both pages (in either order, or back and forth) are left out of both variants, purchases and all; putting them in the variant they saw first, or in both, keeps them. A user in two different experiments is not mixed.
INSERT INTO experiment_exposures VALUES
    (301, 31, 'upgrade_page_annual', 'control',      '2025-06-02 08:00:00'),
    (302, 32, 'upgrade_page_annual', 'control',      '2025-06-02 09:00:00'),
    (303, 32, 'upgrade_page_annual', 'control',      '2025-06-03 09:00:00'),
    (304, 32, 'upgrade_page_annual', 'annual_first', '2025-06-04 09:00:00'),
    (305, 33, 'upgrade_page_annual', 'annual_first', '2025-06-02 10:30:00'),
    (306, 33, 'upgrade_page_annual', 'control',      '2025-06-02 10:31:00'),
    (307, 34, 'upgrade_page_annual', 'annual_first', '2025-06-03 12:00:00'),
    (308, 35, 'upgrade_page_annual', 'annual_first', '2025-06-03 13:15:00'),
    (309, 36, 'upgrade_page_annual', 'control',      '2025-06-04 16:40:00'),
    (310, 37, 'upgrade_page_annual', 'control',      '2025-06-04 17:00:00'),
    (311, 37, 'upgrade_page_annual', 'annual_first', '2025-06-05 17:00:00'),
    (312, 37, 'upgrade_page_annual', 'control',      '2025-06-06 17:00:00'),
    (313, 38, 'upgrade_page_annual', 'control',      '2025-06-05 08:20:00'),
    (314, 38, 'search_bar_redesign', 'command_bar',  '2025-06-01 07:00:00'),
    (315, 39, 'search_bar_redesign', 'control',      '2025-06-01 07:30:00'),
    (316, 39, 'search_bar_redesign', 'command_bar',  '2025-06-02 07:30:00');
INSERT INTO events VALUES
    (401, 32, 'upgrade_purchase', '2025-06-04 09:03:00'),
    (402, 33, 'upgrade_view',     '2025-06-02 10:31:00'),
    (403, 34, 'upgrade_purchase', '2025-06-03 12:10:00'),
    (404, 36, 'upgrade_purchase', '2025-06-06 20:00:00'),
    (405, 37, 'upgrade_purchase', '2025-06-06 17:05:00'),
    (406, 39, 'upgrade_purchase', '2025-06-03 09:00:00'),
    (407, 31, 'note_create',      '2025-06-02 08:15:00');

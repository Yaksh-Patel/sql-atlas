-- name: Untagged clicks
-- checks: URLs with no query string, or a query string without utm_campaign, are counted together under '(untagged)', not as NULL and not dropped.
INSERT INTO clicks VALUES
    (10050, 1050, '2025-07-04 07:10:00', 'https://brightfern.example/'),
    (10051, 1051, '2025-07-04 08:22:31', 'https://brightfern.example/hoses?utm_source=search&utm_medium=cpc'),
    (10052, 1052, '2025-07-04 09:47:58', 'https://brightfern.example/hoses/reels'),
    (10053, 1053, '2025-07-04 12:00:00', 'https://brightfern.example/watering-cans?utm_campaign=water-wise&utm_source=email'),
    (10054, 1054, '2025-07-05 15:35:16', 'https://brightfern.example/watering-cans?utm_content=hero-image');

-- name: The newest record is the most complete
-- checks: A survivor created after all its duplicates, with the highest id, still wins because it has the most filled fields; a timestamp tie is broken by the earlier created_at, not the id.
INSERT INTO applicants VALUES
    (8001, 'Abel Thorne',   'abel.thorne@postbox.example', NULL,           NULL,                               NULL,                               '2025-02-10 08:00:00'),
    (8002, 'Abel Thorne',   'abel.thorne@postbox.example', '07700 902002', NULL,                               NULL,                               '2025-03-15 08:00:00'),
    (8003, 'Abel Thorne',   'abel.thorne@postbox.example', '07700 902002', 'https://files.example/cv/at.pdf', 'https://portfolio.example/athorne', '2025-06-30 08:00:00'),
    (8004, 'Beatrix Lomas', 'beatrix.lomas@inbox.example', '07700 902004', NULL,                               NULL,                               '2025-05-05 12:00:00'),
    (8005, 'Beatrix Lomas', 'beatrix.lomas@inbox.example', NULL,           'https://files.example/cv/bl.pdf', NULL,                               '2025-05-05 11:59:59');

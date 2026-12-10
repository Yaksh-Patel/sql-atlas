-- name: Missing and blank emails
-- checks: Records with a NULL, empty or all-spaces email never match anything, even with the same name and phone as each other; only the real pair is merged.
INSERT INTO applicants VALUES
    (3001, 'Lior Benamou',  NULL,  '07700 900333', NULL,                               NULL, '2025-07-01 09:00:00'),
    (3002, 'Lior Benamou',  NULL,  '07700 900333', 'https://files.example/cv/lb.pdf', NULL, '2025-07-02 09:00:00'),
    (3003, 'Mina Takeda',   '',    NULL,           NULL,                               NULL, '2025-07-03 10:00:00'),
    (3004, 'Mina Takeda',   '  ',  '07700 900444', NULL,                               NULL, '2025-07-04 10:00:00'),
    (3005, 'Nell Ashworth', ' ',   NULL,           'https://files.example/cv/na.pdf', NULL, '2025-07-05 11:00:00'),
    (3006, 'Orrin Vale',    'orrin.vale@postbox.example', NULL, NULL, NULL, '2025-07-06 12:00:00'),
    (3007, 'Orrin Vale',    'orrin.vale@postbox.example', NULL, NULL, 'https://portfolio.example/ovale', '2025-07-08 12:00:00'),
    (3008, 'Pia Lundgren',  NULL,  NULL,           NULL,                               NULL, '2025-07-09 13:00:00');

-- name: Nobody applied twice
-- checks: Every real email is different, and the only repeats are missing or blank emails, so there is nothing to merge and the result is empty.
INSERT INTO applicants VALUES
    (7001, 'Wes Abara',     'wes.abara@postbox.example',   '07700 901001', NULL, NULL, '2025-10-01 09:00:00'),
    (7002, 'Xenia Pollard', 'xenia.pollard@inbox.example', NULL, 'https://files.example/cv/xp.pdf', NULL, '2025-10-02 09:00:00'),
    (7003, 'Yann Duval',    NULL,                          '07700 901003', NULL, NULL, '2025-10-03 09:00:00'),
    (7004, 'Yann Duval',    NULL,                          '07700 901003', NULL, NULL, '2025-10-04 09:00:00'),
    (7005, 'Zola Mbeki',    '',                            NULL, NULL, NULL, '2025-10-05 09:00:00'),
    (7006, 'Zola Mbeki',    '',                            NULL, NULL, NULL, '2025-10-06 09:00:00');

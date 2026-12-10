-- name: Records from the same import batch
-- checks: Two records with the same email, the same number of filled fields and the same created_at (one import batch) are settled by the lower applicant_id; the higher id is stored first.
INSERT INTO applicants VALUES
    (5014, 'Sana Mirza',    'sana.mirza@postbox.example', '07700 900777', NULL, NULL, '2025-09-01 00:00:00'),
    (5012, 'Sana Mirza',    'Sana.Mirza@postbox.example', NULL, 'https://files.example/cv/sm.pdf', NULL, '2025-09-01 00:00:00'),
    (5013, 'Sana Mirza',    'sana.mirza@postbox.example', NULL, NULL, NULL, '2025-09-01 00:00:00'),
    (5023, 'Teodor Ilic',   'teodor.ilic@inbox.example', '07700 900888', 'https://files.example/cv/ti.pdf', NULL, '2025-09-01 00:00:00'),
    (5021, 'Teodor Ilic',   'teodor.ilic@inbox.example', '07700 900888', 'https://files.example/cv/ti.pdf', NULL, '2025-09-01 00:00:00'),
    (5022, 'Teodor Ilic',   'teodor.ilic@inbox.example', NULL, NULL, 'https://portfolio.example/tilic', '2025-09-01 00:00:00');

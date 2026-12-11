-- name: Same email, different name; seconds apart
-- checks: Records with the same email are one person even when the names differ; created_at is compared to the second, so of two equal records created in the same minute the earlier one is kept, not the lower id.
INSERT INTO applicants VALUES
    (3001, 'Kim Lee',       'kim.lee@mail.example',       '07700 900311', NULL,                              NULL, '2025-04-02 09:00:00'),
    (3002, 'Kimberly Lee',  'Kim.Lee@mail.example',       '07700 900311', 'https://files.example/cv/kl2.pdf', NULL, '2025-05-10 14:30:00'),
    (3003, 'Orrin Vasquez', 'orrin.v@inbox.example',      NULL,           NULL,                              NULL, '2025-03-18 10:15:40'),
    (3004, 'orrin vasquez', 'orrin.v@inbox.example',      NULL,           NULL,                              NULL, '2025-03-18 10:15:05');

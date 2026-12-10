-- name: Deactivated accounts
-- checks: Accounts that were deactivated stop posting, so they look quiet; they get no email and must be left out.
INSERT INTO users VALUES
    (4401, 'pottery_pip',    'active'),
    (4402, 'yarnbarn_yu',    'deactivated'),
    (4403, 'chutney_chen',   'deactivated'),
    (4404, 'hedgerow_hal',   'active');
INSERT INTO posts VALUES
    (604001, 4401, '2025-10-06 12:00:00'),
    (604002, 4402, '2025-10-07 12:00:00'),
    (604003, 4402, '2025-10-08 12:00:00'),
    (604004, 4402, '2025-10-09 12:00:00'),
    (604005, 4403, '2025-10-21 18:00:00'),
    (604006, 4403, '2025-11-21 18:00:00'),
    (604007, 4404, '2025-10-13 09:00:00'),
    (604008, 4404, '2025-10-14 09:00:00');

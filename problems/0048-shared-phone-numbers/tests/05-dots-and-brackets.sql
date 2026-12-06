-- name: Dots and brackets
-- checks: Copies that differ only by full stops or round brackets are the same number; stripping spaces and hyphens alone is not enough.
INSERT INTO phone_verifications VALUES
    (810401, 4051, '(020) 7946 0815',  '2024-02-17 12:12:12'),
    (810402, 4052, '020 7946 0815',    '2024-03-05 18:40:33'),
    (810403, 4053, '0161.496.0974',    '2024-03-29 07:25:46'),
    (810404, 4054, '0161 496 0974',    '2024-04-11 21:53:08'),
    (810405, 4055, '(07700) 900.432',  '2024-05-19 10:06:27'),
    (810406, 4056, '07700900432',      '2024-06-24 14:48:59'),
    (810407, 4057, '020 7946 0123',    '2024-07-30 09:31:14');

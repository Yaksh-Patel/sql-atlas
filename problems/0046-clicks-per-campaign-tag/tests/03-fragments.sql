-- name: Fragments after the tag
-- checks: A '#fragment' straight after the tag value is not part of the tag; a fragment on a URL without a query string leaves the click untagged.
INSERT INTO clicks VALUES
    (10030, 1030, '2025-06-01 10:00:00', 'https://brightfern.example/ferns?utm_source=social&utm_campaign=fern-friday#care-guide'),
    (10031, 1031, '2025-06-01 10:05:10', 'https://brightfern.example/ferns?utm_source=social&utm_campaign=fern-friday'),
    (10032, 1032, '2025-06-01 11:40:00', 'https://brightfern.example/ferns/boston?utm_campaign=fern-friday#reviews'),
    (10033, 1033, '2025-06-01 12:15:27', 'https://brightfern.example/ferns#reviews'),
    (10034, 1034, '2025-06-02 09:00:00', 'https://brightfern.example/cacti?utm_campaign=desert-dwellers&utm_source=video#top');

-- name: Tag in any position
-- checks: utm_campaign may be the first, a middle or the last parameter; every position gives the same tag.
INSERT INTO clicks VALUES
    (10020, 1020, '2025-05-10 08:00:00', 'https://brightfern.example/roses?utm_campaign=rose-week&utm_source=search&utm_medium=cpc'),
    (10021, 1021, '2025-05-10 08:12:45', 'https://brightfern.example/roses?utm_source=search&utm_campaign=rose-week&utm_medium=cpc'),
    (10022, 1022, '2025-05-10 09:31:02', 'https://brightfern.example/roses/climbing?utm_source=email&utm_medium=newsletter&utm_campaign=rose-week'),
    (10023, 1023, '2025-05-10 11:47:19', 'https://brightfern.example/compost?utm_medium=cpc&utm_campaign=soil-care'),
    (10024, 1024, '2025-05-11 16:05:33', 'https://brightfern.example/compost?utm_source=display&utm_medium=banner&utm_content=v2&utm_campaign=soil-care'),
    (10025, 1020, '2025-05-12 07:22:58', 'https://brightfern.example/roses?utm_campaign=rose-week');

-- name: Mixed-case tags
-- checks: The same tag typed in upper, lower and mixed case counts as one lower-case tag.
INSERT INTO clicks VALUES
    (10040, 1040, '2025-03-15 08:30:00', 'https://brightfern.example/seeds?utm_campaign=Grow-Your-Own&utm_source=search'),
    (10041, 1041, '2025-03-15 09:45:12', 'https://brightfern.example/seeds?utm_campaign=GROW-YOUR-OWN&utm_source=display'),
    (10042, 1042, '2025-03-15 13:02:44', 'https://brightfern.example/seeds/tomato?utm_source=email&utm_campaign=grow-your-own'),
    (10043, 1043, '2025-03-16 17:18:05', 'https://brightfern.example/gloves?utm_campaign=Garden_Gift_2025'),
    (10044, 1044, '2025-03-16 18:40:39', 'https://brightfern.example/gloves?utm_campaign=garden_gift_2025&utm_source=social');

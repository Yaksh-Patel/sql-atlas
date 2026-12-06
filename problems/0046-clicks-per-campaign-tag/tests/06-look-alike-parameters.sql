-- name: Look-alike parameter names
-- checks: orig_utm_campaign and utm_campaign_id are not the tag: a shared link with orig_utm_campaign first still uses utm_campaign, and one with only orig_utm_campaign is untagged.
INSERT INTO clicks VALUES
    (10060, 1060, '2025-08-20 10:00:00', 'https://brightfern.example/lavender?orig_utm_campaign=herb_kit_launch&utm_campaign=scent-garden&utm_source=share'),
    (10061, 1061, '2025-08-20 10:31:07', 'https://brightfern.example/lavender?orig_utm_campaign=scent-garden&utm_source=share'),
    (10062, 1062, '2025-08-20 11:12:49', 'https://brightfern.example/lavender?utm_campaign_id=77&utm_campaign=scent-garden'),
    (10063, 1063, '2025-08-21 08:05:26', 'https://brightfern.example/basil?utm_source=share&orig_utm_campaign=herb_kit_launch'),
    (10064, 1064, '2025-08-21 09:44:13', 'https://brightfern.example/basil?utm_campaign=herb_kit_launch');

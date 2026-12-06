-- name: Sample
-- checks: The example from the statement: tags in different positions and cases, a fragment, a shared link, and clicks with no tag.
INSERT INTO clicks VALUES
    (10000, 1001, '2025-04-02 08:14:09', 'https://brightfern.example/bulbs?utm_campaign=Spring-Bulbs&utm_source=search'),
    (10001, 1002, '2025-04-02 09:30:12', 'https://brightfern.example/bulbs/tulips?utm_source=newsletter&utm_medium=email&utm_campaign=spring-bulbs'),
    (10002, 1003, '2025-04-02 11:05:47', 'https://brightfern.example/herbs/basil?utm_campaign=herb_kit_launch&utm_source=social#reviews'),
    (10003, 1004, '2025-04-02 12:40:03', 'https://brightfern.example/herbs?utm_source=social&utm_campaign=Herb_Kit_Launch#sizes'),
    (10004, 1005, '2025-04-02 13:12:55', 'https://brightfern.example/'),
    (10005, 1006, '2025-04-02 14:26:31', 'https://brightfern.example/tools/trowels?utm_source=display&utm_content=banner-b'),
    (10006, 1001, '2025-04-03 07:58:20', 'https://brightfern.example/bulbs?orig_utm_campaign=spring-bulbs&utm_campaign=summer-sale&utm_source=share'),
    (10007, 1007, '2025-04-03 10:44:16', 'https://brightfern.example/pots?utm_campaign=SUMMER-SALE&utm_source=search'),
    (10008, 1008, '2025-04-03 15:03:38', 'https://brightfern.example/pots/terracotta?utm_campaign_id=48&utm_campaign=summer-sale'),
    (10009, 1009, '2025-04-03 18:21:09', 'https://brightfern.example/seeds?utm_source=video&utm_campaign=grow-your-own'),
    (10010, 1010, '2025-04-04 09:09:41', 'https://brightfern.example/seeds#offers'),
    (10011, 1003, '2025-04-04 20:35:27', 'https://brightfern.example/herbs/mint?utm_campaign=herb_kit_launch');

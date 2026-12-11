-- name: Comeback subscription with a lower id
-- checks: The subscription a viewer comes back on has a lower subscription_id than the one they left (816 then 811), both charged in March: the last charge by time is the MRR.
INSERT INTO subscriptions VALUES
    (816, 85, 'premium', '2025-02-03 09:00:00'),
    (811, 85, 'basic',   '2025-03-25 14:00:00');
INSERT INTO payments VALUES
    (98104, 816, '2025-02-03 09:00:00', 1599),
    (98101, 816, '2025-03-03 09:00:00', 1599),
    (98103, 811, '2025-03-25 14:00:00', 599),
    (98102, 811, '2025-04-25 14:00:00', 599);

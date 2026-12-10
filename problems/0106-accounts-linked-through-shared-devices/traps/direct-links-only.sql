-- No recursion: names each account's group by the smallest id among itself and the accounts it shares a device with directly, so links of links are missed.
WITH links AS (
    SELECT DISTINCT a.player_id AS account_id, b.player_id AS linked_id
    FROM device_logins a
    JOIN device_logins b ON b.device_id = a.device_id
                        AND b.player_id <> a.player_id
)
SELECT account_id AS player_id,
       LEAST(account_id, MIN(linked_id)) AS group_id
FROM links
GROUP BY account_id;

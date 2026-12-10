-- Pairs logins on the same device without requiring two different accounts, so every account is linked to itself and accounts that share no device come back as a group of one.
WITH RECURSIVE links AS (
    SELECT DISTINCT a.player_id AS account_id, b.player_id AS linked_id
    FROM device_logins a
    JOIN device_logins b ON b.device_id = a.device_id
),
reach AS (
    SELECT DISTINCT account_id AS start_id, account_id AS reached_id
    FROM links

    UNION

    SELECT r.start_id, l.linked_id
    FROM reach r
    JOIN links l ON l.account_id = r.reached_id
)
SELECT start_id AS player_id,
       MIN(reached_id) AS group_id
FROM reach
GROUP BY start_id;

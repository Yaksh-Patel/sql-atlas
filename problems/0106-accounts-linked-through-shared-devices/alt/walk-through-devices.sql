-- Walk the logins table itself, account to device to account, without building a table of links first; an account starts a walk only if another account has used one of its devices.
WITH RECURSIVE reach AS (
    SELECT DISTINCT a.player_id AS start_id, a.player_id AS reached_id
    FROM device_logins a
    WHERE EXISTS (SELECT 1 FROM device_logins b
                  WHERE b.device_id = a.device_id AND b.player_id <> a.player_id)

    UNION

    SELECT r.start_id, d2.player_id
    FROM reach r
    JOIN device_logins d1 ON d1.player_id = r.reached_id
    JOIN device_logins d2 ON d2.device_id = d1.device_id
)
SELECT start_id AS player_id,
       MIN(reached_id) AS group_id
FROM reach
GROUP BY start_id;

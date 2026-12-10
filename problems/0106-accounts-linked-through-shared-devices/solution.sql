WITH RECURSIVE links AS (
    -- Two accounts on one device are linked, in both directions (a device shared by three
    -- accounts gives six rows). An account is never linked to itself.
    SELECT DISTINCT a.player_id AS account_id, b.player_id AS linked_id
    FROM device_logins a
    JOIN device_logins b ON b.device_id = a.device_id
                        AND b.player_id <> a.player_id
),
reach AS (
    -- Every linked account reaches itself ...
    SELECT DISTINCT account_id AS start_id, account_id AS reached_id
    FROM links

    UNION   -- not UNION ALL: links form cycles, and UNION drops the pairs already found

    -- ... and every account linked to one it already reaches.
    SELECT r.start_id, l.linked_id
    FROM reach r
    JOIN links l ON l.account_id = r.reached_id
)
SELECT start_id AS player_id,
       MIN(reached_id) AS group_id
FROM reach
GROUP BY start_id;

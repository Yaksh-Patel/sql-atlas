-- Uses UNION ALL, which never ends on a cycle, and stops it with a hop limit (four links from the start) instead of UNION: a group whose smallest account is five or more links away gets the wrong name.
WITH RECURSIVE links AS (
    SELECT DISTINCT a.player_id AS account_id, b.player_id AS linked_id
    FROM device_logins a
    JOIN device_logins b ON b.device_id = a.device_id
                        AND b.player_id <> a.player_id
),
reach AS (
    SELECT DISTINCT account_id AS start_id, account_id AS reached_id, 0 AS hops
    FROM links

    UNION ALL

    SELECT r.start_id, l.linked_id, r.hops + 1
    FROM reach r
    JOIN links l ON l.account_id = r.reached_id
    WHERE r.hops < 4
)
SELECT start_id AS player_id,
       MIN(reached_id) AS group_id
FROM reach
GROUP BY start_id;

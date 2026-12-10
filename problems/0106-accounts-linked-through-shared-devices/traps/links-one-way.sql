-- Stores each link once, from the smaller account id to the larger, and walks only upwards; an account whose group's smallest id is reached through a larger account (3008 and 3002 both linked to 3012) never meets it.
WITH RECURSIVE links AS (
    SELECT DISTINCT a.player_id AS lower_id, b.player_id AS higher_id
    FROM device_logins a
    JOIN device_logins b ON b.device_id = a.device_id
                        AND b.player_id > a.player_id
),
reach AS (
    SELECT DISTINCT lower_id AS root_id, lower_id AS reached_id
    FROM links

    UNION

    SELECT r.root_id, l.higher_id
    FROM reach r
    JOIN links l ON l.lower_id = r.reached_id
)
SELECT reached_id AS player_id,
       MIN(root_id) AS group_id
FROM reach
GROUP BY reached_id;

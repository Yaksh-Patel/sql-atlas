-- The weapon is matched as [a-z ]+ instead of lower-case words separated by single spaces: a line cut off after a space inside the weapon ('with frost ') still counts.
WITH kills AS (
    SELECT l.match_id, lower(r.m[1]) AS killer, lower(r.m[2]) AS victim, lower(r.m[3]) AS assister,
           r.m[1] AS raw_killer, r.m[2] AS raw_victim
    FROM match_log l
    CROSS JOIN LATERAL regexp_match(l.line, '^\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [a-z ]+)?(?: \(assist: (\w+)\))?$') AS r(m)
    WHERE r.m IS NOT NULL
),
credits AS (
    SELECT match_id, killer AS handle, 1 AS kill, 0 AS assist, 0 AS death FROM kills WHERE killer <> victim
    UNION ALL
    SELECT match_id, assister, 0, 1, 0 FROM kills WHERE assister IS NOT NULL
    UNION ALL
    SELECT match_id, victim, 0, 0, 1 FROM kills WHERE true
),
board AS (
    SELECT match_id, handle, SUM(kill) AS kills, SUM(assist) AS assists, SUM(death) AS deaths
    FROM credits GROUP BY match_id, handle
)
SELECT match_id, handle, kills, assists, deaths,
       RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC) AS position
FROM board
ORDER BY match_id, position, handle;

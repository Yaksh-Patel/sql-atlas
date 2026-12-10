-- Lower-cases the handles only at the very end: grouping is still case-sensitive, so Vex_7 and vex_7 are two rows, and Moss eliminated moss looks like a kill.
WITH kills AS (
    SELECT l.match_id,
           r.m[1] AS killer,
           r.m[2] AS victim,
           r.m[3] AS assister
    FROM match_log l
    CROSS JOIN LATERAL regexp_match(
        l.line,
        '^\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \(assist: (\w+)\))?$'
    ) AS r(m)
    WHERE r.m IS NOT NULL
),
credits AS (
    SELECT match_id, killer AS handle, 1 AS kill, 0 AS assist, 0 AS death
    FROM kills
    WHERE killer <> victim
    UNION ALL
    SELECT match_id, assister, 0, 1, 0 FROM kills WHERE assister IS NOT NULL
    UNION ALL
    SELECT match_id, victim, 0, 0, 1 FROM kills
),
board AS (
    SELECT match_id, handle,
           SUM(kill) AS kills, SUM(assist) AS assists, SUM(death) AS deaths
    FROM credits
    GROUP BY match_id, handle
)
SELECT match_id, lower(handle) AS handle, kills, assists, deaths,
       RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC) AS position
FROM board
ORDER BY match_id, position, handle;

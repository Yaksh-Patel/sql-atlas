-- Once a regex has checked the whole line, killer and victim sit at fixed word positions, so split_part can take them; each player is joined to the kill lines that name them, and the position is counted with a correlated subquery instead of RANK.
WITH kills AS (
    SELECT match_id,
           lower(split_part(line, ' ', 2))                 AS killer,
           lower(split_part(line, ' ', 4))                 AS victim,
           lower(substring(line from '\(assist: (\w+)\)$')) AS assister
    FROM match_log
    WHERE line ~ '^\[\d\d:\d\d\] \w+ eliminated \w+( with [a-z]+( [a-z]+)*)?( \(assist: \w+\))?$'
),
players AS (
    SELECT match_id, killer AS handle FROM kills
    UNION
    SELECT match_id, victim FROM kills
    UNION
    SELECT match_id, assister FROM kills WHERE assister IS NOT NULL
),
board AS (
    SELECT p.match_id, p.handle,
           COUNT(*) FILTER (WHERE k.killer = p.handle AND k.victim <> p.handle) AS kills,
           COUNT(*) FILTER (WHERE k.assister = p.handle)                       AS assists,
           COUNT(*) FILTER (WHERE k.victim = p.handle)                         AS deaths
    FROM players p
    JOIN kills k
      ON k.match_id = p.match_id
     AND p.handle IN (k.killer, k.victim, k.assister)
    GROUP BY p.match_id, p.handle
)
SELECT b.match_id, b.handle, b.kills, b.assists, b.deaths,
       1 + (SELECT COUNT(*) FROM board o
            WHERE o.match_id = b.match_id
              AND (o.kills > b.kills OR (o.kills = b.kills AND o.assists > b.assists))) AS position
FROM board b
ORDER BY match_id, position, handle;

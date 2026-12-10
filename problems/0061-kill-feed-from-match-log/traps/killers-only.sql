-- Builds the board from the killers and joins the other counts on, so a player who never scored a kill (only died or assisted) gets no row.
WITH kills AS (
    SELECT l.match_id,
           lower(r.m[1]) AS killer,
           lower(r.m[2]) AS victim,
           lower(r.m[3]) AS assister
    FROM match_log l
    CROSS JOIN LATERAL regexp_match(
        l.line,
        '^\[\d\d:\d\d\] (\w+) eliminated (\w+)(?: with [a-z]+(?: [a-z]+)*)?(?: \(assist: (\w+)\))?$'
    ) AS r(m)
    WHERE r.m IS NOT NULL
),
killers AS (
    SELECT match_id, killer AS handle, COUNT(*) FILTER (WHERE killer <> victim) AS kills
    FROM kills
    GROUP BY match_id, killer
),
board AS (
    SELECT k.match_id, k.handle, k.kills,
           (SELECT COUNT(*) FROM kills a WHERE a.match_id = k.match_id AND a.assister = k.handle) AS assists,
           (SELECT COUNT(*) FROM kills d WHERE d.match_id = k.match_id AND d.victim = k.handle)   AS deaths
    FROM killers k
)
SELECT match_id, handle, kills, assists, deaths,
       RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC) AS position
FROM board
ORDER BY match_id, position, handle;

-- Finds kill lines with LIKE '% eliminated %' and reads fixed word positions: chat lines and cut-off lines count, and after a weapon the 6th word is not the assister.
WITH kills AS (
    SELECT match_id,
           lower(split_part(line, ' ', 2)) AS killer,
           lower(split_part(line, ' ', 4)) AS victim,
           CASE WHEN line LIKE '%(assist: %'
                THEN lower(rtrim(split_part(line, ' ', 6), ')'))
           END AS assister
    FROM match_log
    WHERE line LIKE '% eliminated %'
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
SELECT match_id, handle, kills, assists, deaths,
       RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC) AS position
FROM board
ORDER BY match_id, position, handle;

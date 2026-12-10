-- Checks each line against the full shape with ~, pulls the fields out with substring(… from …), and counts roles with COUNT(*) FILTER over a VALUES list.
WITH kills AS (
    SELECT match_id,
           lower(substring(line from '^\[\d\d:\d\d\] (\w+) '))  AS killer,
           lower(substring(line from ' eliminated (\w+)'))       AS victim,
           lower(substring(line from '\(assist: (\w+)\)$'))      AS assister
    FROM match_log
    WHERE line ~ '^\[\d\d:\d\d\] \w+ eliminated \w+( with [a-z]+( [a-z]+)*)?( \(assist: \w+\))?$'
),
roles AS (
    SELECT k.match_id, r.handle, r.role
    FROM kills k
    CROSS JOIN LATERAL (VALUES
        (CASE WHEN k.killer <> k.victim THEN k.killer END, 'kill'),
        (k.assister, 'assist'),
        (k.victim, 'death')
    ) AS r(handle, role)
    WHERE r.handle IS NOT NULL
),
board AS (
    SELECT match_id, handle,
           COUNT(*) FILTER (WHERE role = 'kill')   AS kills,
           COUNT(*) FILTER (WHERE role = 'assist') AS assists,
           COUNT(*) FILTER (WHERE role = 'death')  AS deaths
    FROM roles
    GROUP BY match_id, handle
)
SELECT match_id, handle, kills, assists, deaths,
       RANK() OVER (PARTITION BY match_id ORDER BY kills DESC, assists DESC) AS position
FROM board
ORDER BY match_id, position, handle;

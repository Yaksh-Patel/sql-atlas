-- Numbers each visitor's events of each type to find the first ones, joins the steps with every rule in the ON clauses, then groups an unpivoted list of gaps against a fixed list of the two transitions.
WITH numbered AS (
    SELECT visitor_id, event_type, occurred_at,
           ROW_NUMBER() OVER (PARTITION BY visitor_id, event_type ORDER BY occurred_at, event_id) AS n
    FROM site_events
),
firsts AS (
    SELECT * FROM numbered WHERE n = 1
),
journeys AS (
    SELECT c.occurred_at AS t1, s.occurred_at AS t2, p.occurred_at AS t3
    FROM firsts c
    JOIN firsts s
      ON s.visitor_id = c.visitor_id
     AND s.event_type = 'signup'
     AND s.occurred_at BETWEEN c.occurred_at AND c.occurred_at + INTERVAL '7 days'
    LEFT JOIN firsts p
      ON p.visitor_id = c.visitor_id
     AND p.event_type = 'purchase'
     AND p.occurred_at BETWEEN s.occurred_at AND c.occurred_at + INTERVAL '7 days'
    WHERE c.event_type = 'ad_click'
),
gaps AS (
    SELECT g.transition, EXTRACT(EPOCH FROM g.gap) / 60 AS minutes
    FROM journeys j
    CROSS JOIN LATERAL (VALUES ('click_to_signup', j.t2 - j.t1),
                               ('signup_to_purchase', j.t3 - j.t2)) AS g (transition, gap)
)
SELECT t.transition,
       COUNT(g.minutes) AS visitors,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY g.minutes)::numeric, 1) AS median_minutes
FROM (VALUES ('click_to_signup'), ('signup_to_purchase')) AS t (transition)
LEFT JOIN gaps g ON g.transition = t.transition
GROUP BY t.transition
ORDER BY t.transition;

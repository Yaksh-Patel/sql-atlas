-- Treats the words null, n/a, none and a lone dash as skips; they are answers.
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE lower(btrim(a.value)) NOT IN ('', 'null', 'n/a', 'none', '-')) AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE lower(btrim(a.value)) NOT IN ('', 'null', 'n/a', 'none', '-')) / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;

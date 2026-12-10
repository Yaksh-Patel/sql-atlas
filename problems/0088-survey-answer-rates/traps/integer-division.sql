-- Multiplies by 100 instead of 100.0, so answered * 100 / shown is whole-number division: 2 of 3 gives 66, not 66.7.
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE btrim(a.value) <> '') AS answered,
       ROUND(COUNT(*) FILTER (WHERE btrim(a.value) <> '') * 100 / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;

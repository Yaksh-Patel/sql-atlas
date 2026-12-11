-- Casts each jsonb value to text and compares with 'null' after stripping quotes: the string "null" is taken for JSON null and becomes a skip.
SELECT a.key AS question, COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE btrim(a.value::text, '" ') NOT IN ('', 'null')) AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE btrim(a.value::text, '" ') NOT IN ('', 'null')) / COUNT(*), 1) AS answer_rate
FROM survey_responses r CROSS JOIN LATERAL jsonb_each(r.answers) AS a (key, value)
GROUP BY a.key;

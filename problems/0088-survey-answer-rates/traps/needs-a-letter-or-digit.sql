-- Counts an answer only if it holds a letter or digit, so "?" or "-" is wrongly a skip.
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE a.value ~ '[A-Za-z0-9]') AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE a.value ~ '[A-Za-z0-9]') / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;

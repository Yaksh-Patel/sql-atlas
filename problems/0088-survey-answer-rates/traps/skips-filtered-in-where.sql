-- Drops skipped answers in WHERE, so shown only counts answers (every rate is 100.0) and a question nobody answered disappears.
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(*) AS answered,
       ROUND(100.0 * COUNT(*) / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
WHERE btrim(a.value) <> ''
GROUP BY a.key;

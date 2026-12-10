-- Counts answers with COUNT(value): JSON null is skipped, but "" and "   " are text, not NULL, so they count as answers.
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(a.value) AS answered,
       ROUND(100.0 * COUNT(a.value) / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;

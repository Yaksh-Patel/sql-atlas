-- Skips only NULL and the exact empty string, so a skipped text box sent as "   " counts as an answer.
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE a.value <> '') AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE a.value <> '') / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
GROUP BY a.key;

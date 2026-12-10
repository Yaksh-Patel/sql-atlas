-- Uses jsonb_each and tests value IS NOT NULL: its value is jsonb, so JSON null is the jsonb value null (not an SQL NULL) and "" is the jsonb string "", and both count as answers.
SELECT a.key AS question,
       COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE a.value IS NOT NULL AND btrim(a.value::text) <> '') AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE a.value IS NOT NULL AND btrim(a.value::text) <> '') / COUNT(*), 1) AS answer_rate
FROM survey_responses r
CROSS JOIN LATERAL jsonb_each(r.answers) AS a (key, value)
GROUP BY a.key;

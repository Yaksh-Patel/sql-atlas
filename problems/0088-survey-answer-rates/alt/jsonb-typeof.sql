-- Keeps the values as jsonb and checks their JSON type: null is skipped, and a string is skipped when its text (#>> '{}') trims to nothing.
WITH flagged AS (
    SELECT a.key AS question,
           CASE
               WHEN jsonb_typeof(a.value) = 'null' THEN 0
               WHEN jsonb_typeof(a.value) = 'string' AND btrim(a.value #>> '{}') = '' THEN 0
               ELSE 1
           END AS is_answer
    FROM survey_responses r,
         jsonb_each(r.answers) AS a
)
SELECT question,
       COUNT(*) AS shown,
       SUM(is_answer) AS answered,
       ROUND(100.0 * SUM(is_answer) / COUNT(*), 1) AS answer_rate
FROM flagged
GROUP BY question;

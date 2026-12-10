-- Lists each response's keys with jsonb_object_keys, then reads the answer with ->> and treats it as skipped when NULLIF(btrim(…), '') is NULL.
WITH shown AS (
    SELECT k.question,
           NULLIF(btrim(r.answers->>k.question), '') AS answer
    FROM survey_responses r
    CROSS JOIN LATERAL jsonb_object_keys(r.answers) AS k (question)
)
SELECT question,
       COUNT(*) AS shown,
       COUNT(answer) AS answered,
       ROUND(100.0 * COUNT(answer) / COUNT(*), 1) AS answer_rate
FROM shown
GROUP BY question;

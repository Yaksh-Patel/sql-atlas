-- Pairs every question with every response, so a response from a survey version that never had the question counts as shown (and unanswered).
WITH questions AS (
    SELECT DISTINCT jsonb_object_keys(answers) AS question
    FROM survey_responses
)
SELECT q.question,
       COUNT(*) AS shown,
       COUNT(*) FILTER (WHERE btrim(r.answers->>q.question) <> '') AS answered,
       ROUND(100.0 * COUNT(*) FILTER (WHERE btrim(r.answers->>q.question) <> '') / COUNT(*), 1) AS answer_rate
FROM questions q
CROSS JOIN survey_responses r
GROUP BY q.question;

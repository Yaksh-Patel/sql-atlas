-- Lists the six months by hand and matches plays with date_trunc on the join.
SELECT m.month,
       COUNT(CASE WHEN p.device = 'tv'     THEN 1 END) AS tv,
       COUNT(CASE WHEN p.device = 'mobile' THEN 1 END) AS mobile,
       COUNT(CASE WHEN p.device = 'tablet' THEN 1 END) AS tablet,
       COUNT(CASE WHEN p.device = 'web'    THEN 1 END) AS web,
       COUNT(p.play_id) AS total
FROM (VALUES (date '2025-01-01'), (date '2025-02-01'), (date '2025-03-01'),
             (date '2025-04-01'), (date '2025-05-01'), (date '2025-06-01')) AS m (month)
LEFT JOIN plays p ON date_trunc('month', p.started_at) = m.month
GROUP BY m.month
ORDER BY m.month;

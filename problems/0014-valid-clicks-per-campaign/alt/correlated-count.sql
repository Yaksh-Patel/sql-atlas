-- A correlated scalar subquery: COUNT over no rows is 0, so no join and no COALESCE are needed.
SELECT c.campaign_id,
       c.name,
       (SELECT COUNT(*)
        FROM clicks AS k
        WHERE k.campaign_id = c.campaign_id
          AND k.is_bot = false) AS clicks
FROM campaigns AS c;

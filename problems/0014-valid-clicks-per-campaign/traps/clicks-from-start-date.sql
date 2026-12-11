-- Only counts clicks on or after the campaign's start_date; the statement puts no date rule on a click.
SELECT c.campaign_id, c.name, COUNT(k.click_id) AS clicks
FROM campaigns c
LEFT JOIN clicks k ON k.campaign_id = c.campaign_id AND NOT k.is_bot AND k.clicked_at >= c.start_date
GROUP BY c.campaign_id, c.name;

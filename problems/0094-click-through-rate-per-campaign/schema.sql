CREATE TABLE campaigns (
    campaign_id int PRIMARY KEY,
    name        text NOT NULL,
    channel     text NOT NULL
);

CREATE TABLE daily_ad_stats (
    campaign_id int NOT NULL,
    stat_date   date NOT NULL,
    impressions int NOT NULL,
    clicks      int NOT NULL,
    PRIMARY KEY (campaign_id, stat_date)
);

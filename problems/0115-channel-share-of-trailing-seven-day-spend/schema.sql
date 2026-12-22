CREATE TABLE campaigns (
    campaign_id int PRIMARY KEY,
    name        text NOT NULL,
    channel     text NOT NULL
);

CREATE TABLE daily_spend (
    campaign_id int NOT NULL REFERENCES campaigns (campaign_id),
    spend_date  date NOT NULL,
    amount      numeric(10,2) NOT NULL,
    PRIMARY KEY (campaign_id, spend_date)
);

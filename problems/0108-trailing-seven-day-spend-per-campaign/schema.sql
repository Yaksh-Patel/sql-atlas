CREATE TABLE daily_spend (
    campaign_id int NOT NULL,
    spend_date  date NOT NULL,
    amount      numeric(10,2) NOT NULL,
    PRIMARY KEY (campaign_id, spend_date)
);

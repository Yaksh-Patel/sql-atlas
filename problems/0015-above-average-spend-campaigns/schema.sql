CREATE TABLE campaigns (
    campaign_id int PRIMARY KEY,
    name        text NOT NULL,
    channel     text NOT NULL,
    start_date  date NOT NULL,
    spend       numeric(10,2)
);

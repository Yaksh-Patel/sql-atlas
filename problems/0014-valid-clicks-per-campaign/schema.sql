CREATE TABLE campaigns (
    campaign_id int PRIMARY KEY,
    name        text NOT NULL,
    channel     text NOT NULL,
    start_date  date NOT NULL
);

CREATE TABLE clicks (
    click_id    bigint PRIMARY KEY,
    campaign_id int NOT NULL,
    clicked_at  timestamp NOT NULL,
    is_bot      boolean NOT NULL
);

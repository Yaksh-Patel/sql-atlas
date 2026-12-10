CREATE TABLE campaigns (
    campaign_id int PRIMARY KEY,
    name        text NOT NULL,
    daily_cap   numeric(10,2)
);

CREATE TABLE ad_charges (
    charge_id   bigint PRIMARY KEY,
    campaign_id int NOT NULL,
    charged_at  timestamp NOT NULL,
    amount      numeric(10,2) NOT NULL
);

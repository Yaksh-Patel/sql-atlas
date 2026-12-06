CREATE TABLE subscriptions (
    subscription_id int PRIMARY KEY,
    viewer_id       int NOT NULL,
    plan            text NOT NULL,
    started_at      timestamp NOT NULL
);

CREATE TABLE payments (
    payment_id      bigint PRIMARY KEY,
    subscription_id int NOT NULL REFERENCES subscriptions (subscription_id),
    paid_at         timestamp NOT NULL,
    amount_pence    int NOT NULL
);

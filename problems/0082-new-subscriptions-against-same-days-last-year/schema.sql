CREATE TABLE plans (
    plan         text PRIMARY KEY,
    screen_limit int NOT NULL
);

CREATE TABLE subscriptions (
    subscription_id int PRIMARY KEY,
    viewer_id       int NOT NULL,
    plan            text NOT NULL REFERENCES plans (plan),
    started_at      timestamp NOT NULL
);

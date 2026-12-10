CREATE TABLE feature_uses (
    use_id   bigint PRIMARY KEY,
    user_id  int NOT NULL,
    feature  text NOT NULL,
    used_at  timestamp NOT NULL
);

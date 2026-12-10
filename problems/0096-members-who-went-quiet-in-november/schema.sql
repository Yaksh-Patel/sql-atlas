CREATE TABLE users (
    user_id        int PRIMARY KEY,
    handle         text NOT NULL,
    account_status text NOT NULL
);

CREATE TABLE posts (
    post_id   bigint PRIMARY KEY,
    user_id   int NOT NULL REFERENCES users (user_id),
    posted_at timestamp NOT NULL
);

CREATE INDEX posts_user_posted ON posts (user_id, posted_at);

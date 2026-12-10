CREATE TABLE users (
    user_id        int PRIMARY KEY,
    handle         text NOT NULL,
    country        text NOT NULL,
    joined_at      timestamp NOT NULL,
    account_status text NOT NULL
);

CREATE TABLE posts (
    post_id    bigint PRIMARY KEY,
    user_id    int NOT NULL REFERENCES users (user_id),
    kind       text NOT NULL,
    posted_at  timestamp NOT NULL,
    deleted_at timestamp
);

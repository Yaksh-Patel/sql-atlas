CREATE TABLE communities (
    community_id int PRIMARY KEY,
    name         text NOT NULL,
    created_at   timestamp NOT NULL
);

CREATE TABLE posts (
    post_id      bigint PRIMARY KEY,
    community_id int NOT NULL REFERENCES communities (community_id),
    user_id      int NOT NULL,
    kind         text NOT NULL,
    posted_at    timestamp NOT NULL,
    reactions    jsonb NOT NULL
);

CREATE TABLE posts (
    post_id               bigint PRIMARY KEY,
    user_id               int NOT NULL,
    reshared_from_post_id bigint REFERENCES posts (post_id),
    posted_at             timestamp NOT NULL,
    deleted_at            timestamp
);

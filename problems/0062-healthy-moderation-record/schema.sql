CREATE TABLE communities (
    community_id int PRIMARY KEY,
    name         text NOT NULL,
    created_at   timestamp NOT NULL
);

CREATE TABLE reports (
    report_id    bigint PRIMARY KEY,
    community_id int NOT NULL REFERENCES communities (community_id),
    post_id      bigint NOT NULL,
    reported_by  int NOT NULL,
    reason       text NOT NULL,
    reported_at  timestamp NOT NULL,
    resolved_at  timestamp
);

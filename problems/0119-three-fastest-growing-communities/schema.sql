CREATE TABLE communities (
    community_id int PRIMARY KEY,
    name         text NOT NULL
);

CREATE TABLE community_monthly_posts (
    community_id int NOT NULL REFERENCES communities (community_id),
    month        date NOT NULL,
    posts        int NOT NULL,
    PRIMARY KEY (community_id, month)
);

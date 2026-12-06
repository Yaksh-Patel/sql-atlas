CREATE TABLE trunk_links (
    from_depot_id int NOT NULL,
    to_depot_id   int NOT NULL,
    hours         numeric(4,1) NOT NULL CHECK (hours > 0),
    PRIMARY KEY (from_depot_id, to_depot_id),
    CHECK (from_depot_id <> to_depot_id)
);

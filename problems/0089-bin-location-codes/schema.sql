CREATE TABLE storage_nodes (
    node_id   int PRIMARY KEY,
    parent_id int,
    kind      text NOT NULL,
    num       int NOT NULL
);

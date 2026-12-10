CREATE TABLE page_loads (
    load_id   bigint PRIMARY KEY,
    user_id   int NOT NULL,
    release   text NOT NULL,
    loaded_at timestamp NOT NULL,
    load_ms   int
);

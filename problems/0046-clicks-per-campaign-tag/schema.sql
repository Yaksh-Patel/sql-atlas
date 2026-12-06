CREATE TABLE clicks (
    click_id    bigint PRIMARY KEY,
    visitor_id  int NOT NULL,
    clicked_at  timestamp NOT NULL,
    landing_url text NOT NULL
);

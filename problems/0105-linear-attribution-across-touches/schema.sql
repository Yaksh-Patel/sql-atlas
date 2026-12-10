CREATE TABLE touches (
    touch_id   bigint PRIMARY KEY,
    visitor_id int NOT NULL,
    channel    text NOT NULL,
    touched_at timestamp NOT NULL
);

CREATE INDEX touches_visitor_time ON touches (visitor_id, touched_at);

CREATE TABLE orders (
    order_id    int PRIMARY KEY,
    visitor_id  int,
    ordered_at  timestamp NOT NULL,
    order_total numeric(10,2) NOT NULL
);

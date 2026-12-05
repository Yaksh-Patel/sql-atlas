CREATE TABLE clicks (
    click_id    bigint PRIMARY KEY,
    campaign_id int NOT NULL,
    visitor_id  int NOT NULL,
    clicked_at  timestamp NOT NULL,
    is_bot      boolean NOT NULL
);

CREATE TABLE orders (
    order_id    int PRIMARY KEY,
    visitor_id  int,
    ordered_at  timestamp NOT NULL,
    order_total numeric(10,2) NOT NULL
);

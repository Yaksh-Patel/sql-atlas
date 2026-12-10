CREATE TABLE volume_tiers (
    tier_id      int PRIMARY KEY,
    from_unit    int NOT NULL,
    to_unit      int,
    discount_pct int NOT NULL
);

CREATE TABLE trade_lines (
    line_id    int PRIMARY KEY,
    order_id   int NOT NULL,
    product_id int NOT NULL,
    quantity   int NOT NULL,
    unit_price numeric(10,2) NOT NULL
);

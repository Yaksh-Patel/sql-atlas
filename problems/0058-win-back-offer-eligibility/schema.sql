CREATE TABLE customers (
    customer_id      int PRIMARY KEY,
    email            text NOT NULL,
    country          text NOT NULL,
    is_vip           boolean NOT NULL,
    marketing_opt_in boolean,
    unsubscribed_at  timestamp,
    last_order_at    timestamp
);

CREATE TABLE suppression_list (
    suppression_id int PRIMARY KEY,
    customer_id    int,
    reason         text NOT NULL,
    added_at       timestamp NOT NULL
);

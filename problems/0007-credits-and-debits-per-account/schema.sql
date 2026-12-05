CREATE TABLE transactions (
    txn_id      bigint PRIMARY KEY,
    account_id  int,
    direction   text NOT NULL,
    amount      numeric(12,2) NOT NULL,
    posted_at   timestamp NOT NULL,
    description text NOT NULL
);

CREATE TABLE accounts (
    account_id      int PRIMARY KEY,
    opening_balance numeric(12,2) NOT NULL
);

CREATE TABLE transactions (
    txn_id      bigint PRIMARY KEY,
    account_id  int,
    direction   text NOT NULL,
    amount      numeric(12,2) NOT NULL,
    posted_at   timestamp NOT NULL,
    description text NOT NULL
);

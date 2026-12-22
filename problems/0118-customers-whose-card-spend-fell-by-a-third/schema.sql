CREATE TABLE customers (
    customer_id int PRIMARY KEY,
    full_name   text NOT NULL
);

CREATE TABLE accounts (
    account_id   int PRIMARY KEY,
    customer_id  int NOT NULL REFERENCES customers (customer_id),
    account_type text NOT NULL
);

CREATE TABLE transactions (
    txn_id            bigint PRIMARY KEY,
    account_id        int REFERENCES accounts (account_id),
    direction         text NOT NULL,
    amount            numeric(12,2) NOT NULL,
    posted_at         timestamp NOT NULL,
    merchant_category text
);

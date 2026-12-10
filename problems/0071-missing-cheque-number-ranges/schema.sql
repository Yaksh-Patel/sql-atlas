CREATE TABLE cheques (
    cheque_id     bigint PRIMARY KEY,
    account_id    int NOT NULL,
    cheque_number int,
    amount        numeric(12,2) NOT NULL,
    presented_at  timestamp NOT NULL
);

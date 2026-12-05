CREATE TABLE loan_status_changes (
    change_id  bigint PRIMARY KEY,
    loan_id    int NOT NULL,
    status     text NOT NULL,
    changed_at timestamp NOT NULL
);

CREATE TABLE direct_messages (
    message_id   bigint PRIMARY KEY,
    sender_id    int NOT NULL,
    recipient_id int NOT NULL,
    sent_at      timestamp NOT NULL,
    CHECK (sender_id <> recipient_id)
);

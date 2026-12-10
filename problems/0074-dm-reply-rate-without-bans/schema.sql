CREATE TABLE users (
    user_id   int PRIMARY KEY,
    handle    text NOT NULL,
    banned_at timestamp
);

CREATE TABLE direct_messages (
    message_id          bigint PRIMARY KEY,
    sender_id           int NOT NULL REFERENCES users (user_id),
    recipient_id        int NOT NULL REFERENCES users (user_id),
    sent_at             timestamp NOT NULL,
    reply_to_message_id bigint,
    CHECK (sender_id <> recipient_id)
);

CREATE INDEX direct_messages_reply_to ON direct_messages (reply_to_message_id);

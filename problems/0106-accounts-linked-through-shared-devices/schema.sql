CREATE TABLE device_logins (
    player_id      int NOT NULL,
    device_id      text NOT NULL,
    first_login_at timestamp NOT NULL,
    PRIMARY KEY (player_id, device_id)
);

CREATE TABLE titles (
    title_id     int PRIMARY KEY,
    name         text NOT NULL,
    genre        text NOT NULL,
    release_year int NOT NULL
);

CREATE TABLE cast_credits (
    title_id         int NOT NULL REFERENCES titles (title_id),
    performer        text NOT NULL,
    billing_position int NOT NULL,
    PRIMARY KEY (title_id, billing_position),
    UNIQUE (title_id, performer)
);

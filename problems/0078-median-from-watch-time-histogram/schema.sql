CREATE TABLE watch_time_histogram (
    genre           text NOT NULL,
    minutes_watched int NOT NULL,
    plays           int NOT NULL,
    PRIMARY KEY (genre, minutes_watched)
);

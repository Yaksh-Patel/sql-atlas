CREATE TABLE runs (
    run_id    int PRIMARY KEY,
    driver_id int NOT NULL,
    depot_id  int NOT NULL,
    run_date  date NOT NULL
);

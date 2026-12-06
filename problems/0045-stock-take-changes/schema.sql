CREATE TABLE previous_count (
    line_id   int PRIMARY KEY,
    shelf     text NOT NULL,
    item_code text NOT NULL,
    quantity  int
);

CREATE TABLE latest_count (
    line_id   int PRIMARY KEY,
    shelf     text NOT NULL,
    item_code text NOT NULL,
    quantity  int
);

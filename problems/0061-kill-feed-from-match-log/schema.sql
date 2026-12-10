CREATE TABLE match_log (
    match_id bigint NOT NULL,
    line_no  int NOT NULL,
    line     text NOT NULL,
    PRIMARY KEY (match_id, line_no)
);

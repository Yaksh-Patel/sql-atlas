CREATE TABLE review_scores (
    employee_id int NOT NULL,
    review_year int NOT NULL,
    q1_score    smallint CHECK (q1_score BETWEEN 1 AND 5),
    q2_score    smallint CHECK (q2_score BETWEEN 1 AND 5),
    q3_score    smallint CHECK (q3_score BETWEEN 1 AND 5),
    q4_score    smallint CHECK (q4_score BETWEEN 1 AND 5),
    PRIMARY KEY (employee_id, review_year)
);

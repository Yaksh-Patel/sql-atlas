CREATE TABLE loans (
    loan_id         int PRIMARY KEY,
    principal       numeric(12,2) NOT NULL CHECK (principal > 0),
    annual_rate     numeric(5,2) NOT NULL CHECK (annual_rate >= 0),
    monthly_payment numeric(12,2) NOT NULL CHECK (monthly_payment > 0),
    issued_on       date NOT NULL
);

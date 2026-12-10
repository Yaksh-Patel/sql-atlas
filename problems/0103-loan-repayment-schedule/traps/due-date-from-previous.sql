-- Steps each due date one month on from the previous due date, so after a short month the day stays cut short (31 January, 29 February, 29 March, …).
WITH RECURSIVE schedule AS (
    SELECT loan_id, 0 AS payment_no, issued_on AS due_on,
           NULL::numeric AS interest,
           NULL::numeric AS payment,
           principal::numeric AS balance_after
    FROM loans
    UNION ALL
    SELECT s.loan_id, s.payment_no + 1,
           (s.due_on + INTERVAL '1 month')::date,
           m.interest,
           LEAST(l.monthly_payment, s.balance_after + m.interest),
           s.balance_after + m.interest - LEAST(l.monthly_payment, s.balance_after + m.interest)
    FROM schedule AS s
    JOIN loans AS l ON l.loan_id = s.loan_id
    CROSS JOIN LATERAL (SELECT ROUND(s.balance_after * l.annual_rate / 1200, 2) AS interest) AS m
    WHERE s.balance_after > 0
)
SELECT loan_id, payment_no, due_on, interest, payment, balance_after
FROM schedule
WHERE payment_no > 0
ORDER BY loan_id, payment_no;

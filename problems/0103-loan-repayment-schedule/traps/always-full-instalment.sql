-- Always takes the full monthly_payment and recurses while the balance is above zero, so the last line overshoots into a negative balance.
WITH RECURSIVE schedule AS (
    SELECT loan_id, 0 AS payment_no,
           NULL::numeric AS interest,
           NULL::numeric AS payment,
           principal::numeric AS balance_after
    FROM loans
    UNION ALL
    SELECT s.loan_id, s.payment_no + 1,
           m.interest,
           l.monthly_payment,
           s.balance_after + m.interest - l.monthly_payment
    FROM schedule AS s
    JOIN loans AS l ON l.loan_id = s.loan_id
    CROSS JOIN LATERAL (SELECT ROUND(s.balance_after * l.annual_rate / 1200, 2) AS interest) AS m
    WHERE s.balance_after > 0
)
SELECT s.loan_id,
       s.payment_no,
       (l.issued_on + s.payment_no * INTERVAL '1 month')::date AS due_on,
       s.interest,
       s.payment,
       s.balance_after
FROM schedule AS s
JOIN loans AS l ON l.loan_id = s.loan_id
WHERE s.payment_no > 0
ORDER BY s.loan_id, s.payment_no;

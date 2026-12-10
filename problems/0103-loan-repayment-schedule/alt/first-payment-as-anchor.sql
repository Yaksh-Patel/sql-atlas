-- Starts the recursion at the first payment, carries the issue date and terms along, and steps the due date from the issue date each time (issued_on + n months), writing the interest out in full where it is needed.
WITH RECURSIVE schedule AS (
    SELECT loan_id, 1 AS payment_no, issued_on, annual_rate, monthly_payment,
           ROUND(principal * annual_rate / 1200, 2) AS interest,
           CASE WHEN principal + ROUND(principal * annual_rate / 1200, 2) <= monthly_payment
                THEN principal + ROUND(principal * annual_rate / 1200, 2)
                ELSE monthly_payment END AS payment,
           GREATEST(principal + ROUND(principal * annual_rate / 1200, 2) - monthly_payment, 0) AS balance_after
    FROM loans
    UNION ALL
    SELECT loan_id, payment_no + 1, issued_on, annual_rate, monthly_payment,
           ROUND(balance_after * annual_rate / 1200, 2),
           CASE WHEN balance_after + ROUND(balance_after * annual_rate / 1200, 2) <= monthly_payment
                THEN balance_after + ROUND(balance_after * annual_rate / 1200, 2)
                ELSE monthly_payment END,
           GREATEST(balance_after + ROUND(balance_after * annual_rate / 1200, 2) - monthly_payment, 0)
    FROM schedule
    WHERE balance_after > 0
)
SELECT loan_id, payment_no,
       (issued_on + make_interval(months => payment_no))::date AS due_on,
       interest, payment, balance_after
FROM schedule
ORDER BY loan_id, payment_no;

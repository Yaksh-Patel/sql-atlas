-- name: Customers level on repeat spend
-- checks: Three customers with the same repeat spend, stored out of order, are listed by customer_id; a customer with 1,000 or more comes above one in the hundreds.
INSERT INTO products VALUES
    (104, 'Dot-grid notebook'),
    (105, 'Brass hook'),
    (106, 'Wool throw'),
    (108, 'Seed packet'),
    (110, 'Arc floor lamp');

INSERT INTO orders VALUES
    (1001, 30, 'delivered', '2025-01-03 09:00:00'),
    (1002, 30, 'delivered', '2025-01-21 17:30:00'),
    (1003, 4, 'delivered', '2025-02-03 09:00:00'),
    (1004, 4, 'delivered', '2025-02-21 17:30:00'),
    (1005, 12, 'delivered', '2025-03-03 09:00:00'),
    (1006, 12, 'delivered', '2025-03-21 17:30:00'),
    (1007, 21, 'delivered', '2025-04-03 09:00:00'),
    (1008, 21, 'delivered', '2025-04-21 17:30:00'),
    (1009, 2, 'delivered', '2025-05-03 09:00:00'),
    (1010, 2, 'delivered', '2025-05-21 17:30:00');

INSERT INTO order_items VALUES
    (1001, 104, 1, 9.00),
    (1002, 104, 1, 9.00),
    (1003, 104, 1, 9.00),
    (1004, 104, 1, 9.00),
    (1005, 108, 2, 2.00),
    (1005, 105, 1, 5.00),
    (1006, 108, 2, 2.00),
    (1006, 105, 1, 5.00),
    (1007, 110, 5, 120.00),
    (1008, 110, 5, 120.00),
    (1009, 106, 5, 36.00),
    (1010, 106, 5, 36.00);

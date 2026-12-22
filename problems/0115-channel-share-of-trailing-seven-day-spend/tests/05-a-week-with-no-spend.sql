-- name: A week with no spend
-- checks: All spend stops on 28 May and starts again on 8 June, so for some days no channel spent anything in the seven days: spend is 0 and the share is blank.
INSERT INTO campaigns VALUES
    (41, 'Peony preview', 'social'),
    (42, 'Tool tune-up', 'email'),
    (43, 'Raised beds', 'display');

INSERT INTO daily_spend VALUES
    (41, '2025-05-27', 150.00),
    (42, '2025-05-28', 50.00),
    (41, '2025-06-08', 45.00),
    (42, '2025-06-10', 105.00);

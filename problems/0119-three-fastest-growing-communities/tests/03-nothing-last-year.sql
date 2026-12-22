-- name: Nothing last year
-- checks: A brand-new community and two that were busy in 2023 but silent in 2024 have no growth to measure. One community did well in 2024 against 2023, which is not what is asked, and its 2025 rise is measured from 2024 alone.
INSERT INTO communities VALUES
    (221, 'Visible Mending'),
    (222, 'Pickle and Ferment'),
    (223, 'Rose Pruners'),
    (224, 'Lino Printing'),
    (225, 'Weeknight Curries'),
    (226, 'Compost Club');

INSERT INTO community_monthly_posts VALUES
    (221, '2025-03-01', 700),
    (223, '2023-03-01', 100),
    (224, '2024-08-01', 200),
    (222, '2023-06-01', 150),
    (224, '2023-01-01', 400),
    (223, '2024-03-01', 600),
    (225, '2023-09-01', 120),
    (226, '2025-02-01', 910),
    (221, '2025-02-01', 500),
    (226, '2024-02-01', 900),
    (223, '2025-03-01', 660),
    (226, '2023-02-01', 110),
    (222, '2025-05-01', 900),
    (224, '2025-08-01', 250),
    (222, '2023-05-01', 150),
    (225, '2025-01-01', 130);

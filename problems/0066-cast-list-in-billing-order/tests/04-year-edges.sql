-- name: Year edges
-- checks: Dramas from exactly 2021 and exactly 2023 are included and those from 2020 and 2024 are not; documentaries and thrillers from inside the range are left out.
INSERT INTO titles VALUES
    (550, 'Early Frost',      'drama',       2020),
    (551, 'The Ferryman''s Daughter', 'drama', 2021),
    (552, 'Last Orders',      'drama',       2023),
    (553, 'Distant Signal',   'drama',       2024),
    (554, 'Reef Watch',       'documentary', 2022),
    (555, 'The Long Night',   'thriller',    2021);

INSERT INTO cast_credits VALUES
    (550, 'Juno Akers',      1),
    (551, 'Owain Teague',    2),
    (551, 'Hester Blyth',    1),
    (552, 'Ruben Calloway',  1),
    (552, 'Mina Oyelaran',   3),
    (552, 'Lars Vinterberg', 2),
    (553, 'Delphine Rault',  1),
    (554, 'Kofi Asante',     1),
    (555, 'Signe Holm',      2),
    (555, 'Ravi Menon',      1);

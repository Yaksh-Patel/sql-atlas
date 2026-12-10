-- name: Shared names and solo casts
-- checks: Two dramas called 'Low Tide' (2021 and 2023) keep separate rows and casts; a one-hander has a single name with no separator; the same performer appears on several titles.
INSERT INTO titles VALUES
    (563, 'Low Tide',          'drama', 2023),
    (560, 'Low Tide',          'drama', 2021),
    (561, 'Monologue for Ada', 'drama', 2022),
    (562, 'Stillwater Farm',   'drama', 2022);

INSERT INTO cast_credits VALUES
    (563, 'Noor Haddad',     1),
    (560, 'Ellis Prenderby', 2),
    (563, 'Ellis Prenderby', 3),
    (560, 'Margit Szabo',    1),
    (561, 'Ada Lindgren',    1),
    (563, 'Corin Blake',     2),
    (562, 'Noor Haddad',     2),
    (562, 'Bram Osei',       1);

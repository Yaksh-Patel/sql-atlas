-- name: Long credits, loaded backwards
-- checks: Casts of six to eight performers loaded in reverse and shuffled order, with gaps in the positions and billing that is far from alphabetical; also position 10 after position 9 (numbers, not text).
INSERT INTO titles VALUES
    (540, 'The Winter Assizes', 'drama', 2022),
    (541, 'Copperhead Road',    'drama', 2021),
    (542, 'Lowland Wives',      'drama', 2023);

INSERT INTO cast_credits VALUES
    (540, 'Agnes Whitlow',   10),
    (540, 'Zofia Brandt',     9),
    (540, 'Mateo Quiroga',    7),
    (540, 'Benedikt Ahl',     4),
    (540, 'Yusuf Demir',      3),
    (540, 'Carys Pellow',     2),
    (540, 'Xander Lowe',      1),
    (541, 'Hugo Wexley',      3),
    (541, 'Una Ferriter',     6),
    (541, 'Desmond Avery',    1),
    (541, 'Talia Monroe',     5),
    (541, 'Freya Lund',       2),
    (541, 'Elias Corran',     4),
    (542, 'Vera Strand',      8),
    (542, 'Oona Belcourt',    1),
    (542, 'Kit Rourke',       6),
    (542, 'Imre Halasz',      3),
    (542, 'Ansel Tierney',    2),
    (542, 'Priya Lal',        4);

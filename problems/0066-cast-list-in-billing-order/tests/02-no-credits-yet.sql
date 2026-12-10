-- name: Titles with no credits yet
-- checks: Three qualifying dramas have no credits at all and must still appear with a NULL cast_list; a comedy's credits must not leak into the answer.
INSERT INTO titles VALUES
    (530, 'Ironbridge',         'drama',  2021),
    (531, 'The Lantern Keeper', 'drama',  2022),
    (532, 'Undertow',           'drama',  2023),
    (533, 'Fennel and Rye',     'drama',  2022),
    (534, 'Bad Week at Bramble', 'comedy', 2022);

INSERT INTO cast_credits VALUES
    (534, 'Nico Hartwell',  1),
    (531, 'Rosalind Achebe', 1),
    (534, 'Ida Sorensen',   2);

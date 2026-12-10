-- name: Sample
-- checks: The example from the statement: dramas from 2020 to 2024 and one comedy, credits loaded out of billing order with a skipped position, and a 2022 drama with no credits yet.
INSERT INTO titles VALUES
    (512, 'The Glass Orchard',   'drama',  2022),
    (503, 'Saltmarsh',           'drama',  2021),
    (518, 'Northbound Lights',   'comedy', 2022),
    (507, 'A Quiet Inheritance', 'drama',  2020),
    (521, 'Harbour of Small Hours', 'drama', 2023),
    (509, 'Cinder Lane',         'drama',  2022),
    (524, 'Paper Kites',         'drama',  2024);

INSERT INTO cast_credits VALUES
    (512, 'Lotte Brand',     3),
    (503, 'Teodor Vass',     2),
    (512, 'Mara Quist',      1),
    (518, 'Gil Okonjo',      1),
    (503, 'Anneke Dorsey',   1),
    (521, 'Wren Ashdown',    5),
    (512, 'Idris Fenwick',   2),
    (507, 'Sol Mirandi',     1),
    (521, 'Bastian Kerr',    1),
    (524, 'Eluned Price',    1),
    (521, 'Céline Arbour',   2),
    (518, 'Pia Lindqvist',   2);

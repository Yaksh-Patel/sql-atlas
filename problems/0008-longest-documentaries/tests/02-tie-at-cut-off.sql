-- name: Three-way tie for fifth place
-- checks: Exactly five rows: of the titles sharing the fifth-longest runtime only the lowest title_id makes the cut.
INSERT INTO titles VALUES
    (611, 'Lanterns on the Fen',   'documentary', 2018, 105),
    (607, 'Weathering Heights',    'documentary', 2016, 105),
    (603, 'The Bellfounders',      'documentary', 2017, 105),
    (600, 'Slow Water',            'documentary', 2015, 140),
    (601, 'Chalk and Cable',       'documentary', 2019, 131),
    (602, 'Ice Road Choir',        'documentary', 2016, 120),
    (604, 'Moth Season',           'documentary', 2018, 110),
    (605, 'Small Engines',         'documentary', 2017,  90),
    (606, 'The Long Shift',        'drama',       2017, 150),
    (608, 'Saltmarsh Radio',       'documentary', 2013, 160);

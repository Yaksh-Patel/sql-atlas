-- name: Release years at both ends of the range
-- checks: 2015 and 2019 releases are included; 2014 and 2020 releases are not, however long they are.
INSERT INTO titles VALUES
    (700, 'Before the Thaw',       'documentary', 2014, 190),
    (701, 'Orchard Keepers',       'documentary', 2015, 118),
    (702, 'Kettle Hole',           'documentary', 2019, 125),
    (703, 'The Ninth Lock',        'documentary', 2020, 185),
    (704, 'Fieldwork',             'documentary', 2017,  96),
    (705, 'Harbour Lights Out',    'documentary', 2019,  99),
    (706, 'Gull Island',           'documentary', 2015,  84),
    (707, 'Seams of Tin',          'documentary', 2018, 102),
    (708, 'Last Bus to Arden',     'comedy',      2016, 170);

-- name: Fewer than five with a runtime
-- checks: Only three qualifying documentaries have a runtime, so the answer has three rows; the ones with a NULL runtime are left out.
INSERT INTO titles VALUES
    (800, 'River of Slate',        'documentary', 2016, NULL),
    (801, 'The Cartographers',     'documentary', 2017, 118),
    (802, 'Wild Bees of Ostrava',  'documentary', 2018, NULL),
    (803, 'Night Shift at Kew',    'documentary', 2015,  93),
    (804, 'Pylon Song',            'documentary', 2019, NULL),
    (805, 'Turning Tides',         'documentary', 2019, 107),
    (806, 'Dust and Diesel',       'documentary', 2016, NULL),
    (807, 'Red Kite Valley',       'thriller',    2018, 112),
    (808, 'Monuments to Rain',     'documentary', 2021, 140);

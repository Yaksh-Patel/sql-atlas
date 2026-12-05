-- name: Ties inside the top five, stored out of order
-- checks: Rows are stored shortest first and tied titles highest id first; output must still be runtime descending, then title_id ascending.
INSERT INTO titles VALUES
    (1012, 'Kiln Fires',           'documentary', 2016,  86),
    (1009, 'Market Day',           'documentary', 2018, 117),
    (1008, 'The Drowned Village',  'documentary', 2015, 117),
    (1011, 'Pennine Way Home',     'documentary', 2019, 117),
    (1006, 'High Water Mark',      'documentary', 2019, 136),
    (1003, 'Tin Mine Echoes',      'documentary', 2017, 136),
    (1001, 'Under Glass',          'documentary', 2017, 155),
    (1010, 'The Night Ferry',      'drama',       2018, 160),
    (1004, 'Shipwrights',          'documentary', 2016, 101);

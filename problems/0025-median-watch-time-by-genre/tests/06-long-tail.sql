-- name: A long tail
-- checks: Most documentary plays are short but two marathon sessions run for hours: the median ignores them, the average doesn't.
INSERT INTO titles VALUES
    (580, 'Tidewater Diaries', 'documentary'),
    (581, 'The Copper Coast',  'documentary'),
    (582, 'Lantern Night',     'drama');

INSERT INTO plays VALUES
    (100, 1, 580, 420),
    (101, 2, 580, 515),
    (102, 3, 581, 600),
    (103, 4, 581, 380),
    (104, 5, 580, 14400),
    (105, 6, 581, 640),
    (106, 7, 580, 510),
    (107, 8, 581, 12950),
    (108, 9, 582, 3600),
    (109, 1, 582, 3720),
    (110, 2, 582, 3540);

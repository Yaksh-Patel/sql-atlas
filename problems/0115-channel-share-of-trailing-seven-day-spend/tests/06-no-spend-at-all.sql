-- name: No spend at all
-- checks: The spend table is empty: every channel has ten rows with 0 and a blank share.
INSERT INTO campaigns VALUES
    (51, 'Autumn trees', 'search'),
    (52, 'Wild meadow', 'email');

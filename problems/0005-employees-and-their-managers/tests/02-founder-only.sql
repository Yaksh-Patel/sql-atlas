-- name: Founder only
-- checks: A one-person company: the founder has no manager and still gets a row, with a NULL manager name.
INSERT INTO employees VALUES
    (1, 'Isolde Penhaligon', NULL, 'Founder');

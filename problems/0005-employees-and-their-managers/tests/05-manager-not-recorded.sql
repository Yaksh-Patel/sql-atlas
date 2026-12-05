-- name: Manager not recorded
-- checks: Besides the chief executive, a new hire with a NULL manager_id is listed with a NULL manager name.
INSERT INTO employees VALUES
    (1, 'Thea Wolstenholme', NULL, 'Chief Executive'),
    (2, 'Nikhil Joshi',      1,    'Head of People'),
    (3, 'Freya MacLeod',     2,    'People Partner'),
    (4, 'Casimir Lenz',      NULL, 'Recruiter'),
    (5, 'Aiyana Brooks',     NULL, 'Graduate Analyst');

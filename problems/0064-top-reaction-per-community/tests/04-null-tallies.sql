-- name: Tallies that failed to load
-- checks: A reaction whose tallies are all JSON null has no total and cannot be top, even though NULL sorts first in a descending order; a null next to real tallies adds nothing.
INSERT INTO communities VALUES
    (211, 'Pickling Pantry', '2025-03-12 13:33:13'),
    (212, 'Cacti Collectors', '2025-04-01 09:00:00');

INSERT INTO posts VALUES
    (600001, 211, 4121, 'photo', '2025-06-01 09:46:25', '{"wow": null, "like": 3}'),
    (600002, 211, 4246, 'photo', '2025-06-05 08:04:01', '{"wow": null, "love": 2}'),
    (600003, 211, 4206, 'poll', '2025-06-10 15:51:48', '{"like": null}'),
    (600004, 212, 4031, 'photo', '2025-06-14 22:34:23', '{"helpful": null, "laugh": 4}'),
    (600005, 212, 4142, 'photo', '2025-06-19 09:16:13', '{"laugh": null, "love": 1}'),
    (600006, 212, 4014, 'photo', '2025-06-23 14:12:10', '{"sad": null}');

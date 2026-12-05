SELECT driver_id FROM runs WHERE depot_id = 2
INTERSECT
SELECT driver_id FROM runs WHERE depot_id = 4;

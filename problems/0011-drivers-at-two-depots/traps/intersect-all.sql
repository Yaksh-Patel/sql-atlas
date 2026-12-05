-- INTERSECT ALL keeps duplicates: a driver with several runs from each depot appears several times.
SELECT driver_id FROM runs WHERE depot_id = 2
INTERSECT ALL
SELECT driver_id FROM runs WHERE depot_id = 4;

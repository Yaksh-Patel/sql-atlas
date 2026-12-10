-- Lists the band edges with VALUES and counts each band's orders in a scalar subquery with >= on the lower edge and < on the upper one (no upper edge for the top band), so an empty band gets 0 without any join.
SELECT b.band,
       (SELECT COUNT(*)
        FROM orders o
        WHERE o.amount >= b.lo
          AND (b.hi IS NULL OR o.amount < b.hi)) AS orders
FROM (VALUES ('0-25', 0, 25), ('25-50', 25, 50), ('50-75', 50, 75),
             ('75-100', 75, 100), ('100-125', 100, 125), ('125-150', 125, 150),
             ('150-175', 150, 175), ('175-200', 175, 200), ('200+', 200, NULL))
     AS b (band, lo, hi)
ORDER BY b.lo;

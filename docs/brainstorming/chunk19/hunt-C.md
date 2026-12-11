Model: `claude-fable-5-2`

# Chunk 19, hunt C: problems 0029 to 0042

Run: `npm run -s hunt:traps -- --only 0029,0030,0031,0032,0033,0034,0035,0036,0037,0038,0039,0040,0041,0042`
→ `209 candidates in 14 problems: 134 caught, 75 holes (0 order-only), 0 errors`.
Candidates are in `_hunt/<NNNN-slug>/`.

Of the 75 that pass: **16 real** (2 Medium, 13 Low, and C-3, which is Medium only if its data is
legal; C-3, C-13 and C-14 rest on what counts as legal data), 28 correct, 22 untestable,
9 far-fetched. No High.

Every proposed test below was checked in a scratch copy of the problems (outside the repo) with
`--problems`: the reference and all 29 `alt/` files pass every new test, and each test catches
the candidates named. All are **new** test files; no existing expected output changes.

## Summary

| Problem | Candidates | Caught | Holes | Errors |
|---|---|---|---|---|
| 0029 last-click-attribution | 18 | 17 | 1 | 0 |
| 0030 season-leaderboard | 16 | 14 | 2 | 0 |
| 0031 mutual-follows | 12 | 4 | 8 | 0 |
| 0032 organisation-size-per-manager | 15 | 13 | 2 | 0 |
| 0033 follow-suggestions | 14 | 8 | 6 | 0 |
| 0034 longest-winning-streak | 16 | 9 | 7 | 0 |
| 0035 products-bought-together | 15 | 12 | 3 | 0 |
| 0036 daily-session-stats | 15 | 12 | 3 | 0 |
| 0037 overdraft-spells | 14 | 9 | 5 | 0 |
| 0038 accounts-over-screen-limit | 15 | 7 | 8 | 0 |
| 0039 quickest-trunk-routes | 14 | 7 | 7 | 0 |
| 0040 provider-busy-blocks | 14 | 9 | 5 | 0 |
| 0041 slow-searches-by-entry-point | 15 | 4 | 11 | 0 |
| 0042 parcel-weight-by-depot | 16 | 9 | 7 | 0 |
| **Total** | **209** | **134** | **75** | **0** |

## Real holes

### C-1, C-2. 0038 `per-day-sweep`, `same-day-self-join` — real, Medium

```sql
-- per-day-sweep
WITH timed AS (SELECT viewer_id, started_at, started_at + seconds_watched * interval '1 second' AS ended_at FROM plays WHERE seconds_watched > 0),
events AS (SELECT viewer_id, started_at AS at, 1 AS delta FROM timed UNION ALL SELECT viewer_id, ended_at, -1 FROM timed),
running AS (SELECT viewer_id, at, delta, SUM(delta) OVER (PARTITION BY viewer_id, at::date ORDER BY at, delta ROWS UNBOUNDED PRECEDING) AS streams FROM events),
peaks AS (SELECT DISTINCT ON (viewer_id) viewer_id, streams AS peak_streams, at AS first_peak_at FROM running ORDER BY viewer_id, streams DESC, at)
SELECT v.viewer_id, v.plan, p.screen_limit, k.peak_streams, k.first_peak_at
FROM peaks k JOIN viewers v ON v.viewer_id = k.viewer_id JOIN plans p ON p.plan = v.plan
WHERE k.peak_streams > p.screen_limit ORDER BY v.viewer_id;

-- same-day-self-join
WITH timed AS (SELECT play_id, viewer_id, started_at, started_at + seconds_watched * interval '1 second' AS ended_at FROM plays WHERE seconds_watched > 0),
at_each_start AS (SELECT s.viewer_id, s.started_at AS at, COUNT(*) AS streams FROM timed s JOIN timed o ON o.viewer_id = s.viewer_id AND o.started_at::date = s.started_at::date AND o.started_at <= s.started_at AND o.ended_at > s.started_at GROUP BY s.play_id, s.viewer_id, s.started_at),
ranked AS (SELECT viewer_id, at, streams, RANK() OVER (PARTITION BY viewer_id ORDER BY streams DESC, at) AS r FROM at_each_start)
SELECT DISTINCT v.viewer_id, v.plan, p.screen_limit, k.streams AS peak_streams, k.at AS first_peak_at
FROM ranked k JOIN viewers v ON v.viewer_id = k.viewer_id JOIN plans p ON p.plan = v.plan WHERE k.r = 1 AND k.streams > p.screen_limit ORDER BY v.viewer_id;
```

Wrong: "An account's **peak** is the largest number of its plays running at the same moment."
Both work day by day, so a play still running from before midnight is forgotten on the next
date. Test 06 has plays that run across midnight, but every peak in the tests is reached with
plays that started on the same date. (The existing trap `plays-per-hour` is the same habit at a
coarser grain.)

**Fix**: new `tests/10-peak-after-midnight.sql`:

```sql
-- name: Peak reached after midnight
-- checks: Plays still running from before midnight count at a moment after it: the peak is reached at 00:10 and 00:05 with plays started the evening before.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (92, 'standard'), (91, 'basic'), (90, 'standard');
INSERT INTO plays VALUES
    (903, 90, 'tablet', '2025-02-15 00:10:00', 1800),
    (901, 90, 'tv',     '2025-02-14 23:30:00', 7200),
    (902, 90, 'mobile', '2025-02-14 23:50:00', 3600),
    (912, 91, 'mobile', '2025-02-15 00:05:00', 600),
    (911, 91, 'tv',     '2025-02-14 23:45:00', 1800),
    (921, 92, 'tv',     '2025-02-14 22:00:00', 3600),
    (922, 92, 'web',    '2025-02-14 23:30:00', 3600),
    (923, 92, 'mobile', '2025-02-15 00:20:00', 1200);
```

Reference: `90, standard, 2, 3, 2025-02-15 00:10:00` and `91, basic, 1, 2, 2025-02-15 00:05:00`.
Both candidates return no rows.

### C-3. 0035 `total-from-lines` — real if an order with no lines is legal data; then Medium

```sql
WITH baskets AS (SELECT DISTINCT oi.order_id, oi.product_id FROM order_items oi JOIN orders o ON o.order_id = oi.order_id WHERE o.status = 'delivered'),
total AS (SELECT (SELECT COUNT(DISTINCT order_id) FROM baskets) AS delivered_orders),
product_orders AS (SELECT product_id, COUNT(*) AS orders_with FROM baskets GROUP BY product_id),
pairs AS (SELECT a.product_id AS product_a, b.product_id AS product_b, COUNT(*) AS orders_together FROM baskets a JOIN baskets b ON b.order_id = a.order_id AND b.product_id > a.product_id GROUP BY a.product_id, b.product_id)
SELECT p.product_a, p.product_b, p.orders_together, ROUND(p.orders_together * t.delivered_orders::numeric / (pa.orders_with * pb.orders_with), 2) AS lift
FROM pairs p CROSS JOIN total t JOIN product_orders pa ON pa.product_id = p.product_a JOIN product_orders pb ON pb.product_id = p.product_b
ORDER BY orders_together DESC, lift DESC, product_a, product_b LIMIT 5;
```

Wrong: "the total number of delivered orders (single-product ones included)" is a count of
`orders`. Counting the orders that appear in the joined lines is the most natural way to write
it once `baskets` exists, and it differs only when a delivered order has no row in `order_items`.
Chunk 18 saw this (review-a L3, second paragraph) and proposed no change.
**Rests on `problems/_domains/e-commerce.md`**, which doesn't say whether an order can have no
lines. If it can't, this is untestable: skip, or add "Every order has at least one line" to the
statement so the form is plainly right.

**Fix (if legal)**: new `tests/12-order-without-lines.sql`:

```sql
-- name: A delivered order with no lines
-- checks: The total counts every delivered order in orders, including one that has no lines in order_items.
INSERT INTO orders VALUES
    (12001, 91, 'delivered'),
    (12002, 92, 'delivered'),
    (12003, 93, 'delivered'),
    (12004, 94, 'delivered');
INSERT INTO order_items VALUES
    (12001, 190, 1, 16.00),
    (12001, 191, 1, 7.50),
    (12002, 190, 2, 16.00),
    (12002, 191, 1, 7.50),
    (12003, 190, 1, 16.00);
```

Reference: `190, 191, 2, 1.33` (2 × 4 over 3 × 2). The candidate gives `1.00` (2 × 3 over 6).

### C-4. 0035 `divide-first` — real, Low

```sql
-- as the reference, with the lift written as
ROUND(p.orders_together::numeric / (pa.orders_with * pb.orders_with) * t.delivered_orders, 2) AS lift
```

Wrong: the lift is "orders together times the total number of delivered orders, divided by the
two order counts multiplied together". Dividing first leaves a quotient cut off after about 20
digits, so a lift that is exactly `x.xx5` can come out a hair below and round down. No test has a
lift on an exact half whose first quotient doesn't terminate. The formula is a natural one to
write, but it only bites on such data, so Low. `alt/support-ratios.sql` (three divisions) and a
float version both still give 0.38 on the test below; any future test with an exact-half lift
should be checked against the alts the same way.

**Fix**: new `tests/13-exact-half-lift.sql` (optionally a line in `explanation.md` → Common
mistakes: "Multiply before you divide: `numeric` division is cut off after a fixed number of
digits, so dividing first can turn an exact 0.375 into 0.37499…"):

```sql
-- name: A lift that ends in an exact half
-- checks: One order holds both products, out of 18 delivered orders with 6 and 8 orders for the two: the lift is 18 over 48, exactly 0.375, shown as 0.38. Dividing before multiplying loses the last digit and gives 0.37.
INSERT INTO orders VALUES
    (13001, 101, 'delivered'),
    (13002, 102, 'delivered'),
    (13003, 103, 'delivered'),
    (13004, 104, 'delivered'),
    (13005, 105, 'delivered'),
    (13006, 106, 'delivered'),
    (13007, 107, 'delivered'),
    (13008, 108, 'delivered'),
    (13009, 109, 'delivered'),
    (13010, 110, 'delivered'),
    (13011, 111, 'delivered'),
    (13012, 112, 'delivered'),
    (13013, 113, 'delivered'),
    (13014, 114, 'delivered'),
    (13015, 115, 'delivered'),
    (13016, 116, 'delivered'),
    (13017, 117, 'delivered'),
    (13018, 118, 'delivered');
INSERT INTO order_items VALUES
    (13001, 195, 1, 22.00),
    (13001, 196, 1, 9.00),
    (13002, 195, 1, 22.00),
    (13003, 195, 1, 22.00),
    (13004, 195, 1, 22.00),
    (13005, 195, 1, 22.00),
    (13006, 195, 1, 22.00),
    (13007, 196, 1, 9.00),
    (13008, 196, 1, 9.00),
    (13009, 196, 1, 9.00),
    (13010, 196, 1, 9.00),
    (13011, 196, 1, 9.00),
    (13012, 196, 1, 9.00),
    (13013, 196, 1, 9.00),
    (13014, 197, 1, 31.50),
    (13015, 197, 1, 31.50),
    (13016, 197, 1, 31.50),
    (13017, 197, 1, 31.50),
    (13018, 197, 2, 31.50);
```

Reference: `195, 196, 1, 0.38`. The candidate gives `0.37`
(`1::numeric / 48 * 18` is 0.37499999999999999994).

### C-5. 0029 `visitor-and-time-partition` — real, Low

```sql
WITH candidates AS (
    SELECT o.order_id, o.order_total, k.campaign_id,
           ROW_NUMBER() OVER (PARTITION BY o.visitor_id, o.ordered_at ORDER BY k.clicked_at DESC, k.click_id DESC) AS pick
    FROM orders o
    LEFT JOIN clicks k
           ON k.visitor_id = o.visitor_id AND NOT k.is_bot
          AND k.clicked_at <= o.ordered_at
          AND k.clicked_at >= o.ordered_at - INTERVAL '7 days'
)
SELECT campaign_id, COUNT(*) AS order_count, SUM(order_total) AS revenue
FROM candidates WHERE pick = 1 GROUP BY campaign_id;
```

Wrong: "each order is credited…" and `order_count` is "the number of orders credited to it".
Keying an order by (visitor, time) merges two orders that share both, and every pair of
NULL-visitor orders placed in the same second. No test (the generated one included) has two
orders at one second.

**Fix**: new `tests/11-orders-at-the-same-second.sql`:

```sql
-- name: Orders at the same second
-- checks: Each order is attributed on its own, even when two orders share a visitor and a second, or are both without a visitor at the same second.
INSERT INTO clicks VALUES
    (10100, 2, 1090, '2025-11-03 09:00:00', false),
    (10101, 4, 1091, '2025-11-03 12:00:00', false);

INSERT INTO orders VALUES
    (80100, 1090, '2025-11-03 10:00:00', 30.00),
    (80101, 1090, '2025-11-03 10:00:00', 45.00),
    (80102, NULL, '2025-11-03 11:15:00', 20.00),
    (80103, NULL, '2025-11-03 11:15:00', 12.50),
    (80104, 1091, '2025-11-03 12:30:00', 60.00);
```

Reference: `2, 2, 75.00`; `4, 1, 60.00`; `NULL, 2, 32.50`. The candidate gives `2, 1, 30.00`;
`4, 1, 60.00`; `NULL, 1, 20.00`.

### C-6, C-7. 0031 `time-order-dedup`, `different-timestamp-only` — real, Low

```sql
-- time-order-dedup
SELECT DISTINCT LEAST(f1.follower_id, f1.followee_id) AS user_a, GREATEST(f1.follower_id, f1.followee_id) AS user_b
FROM follows f1 JOIN follows f2 ON f2.follower_id = f1.followee_id AND f2.followee_id = f1.follower_id
WHERE f1.followed_at < f2.followed_at AND f1.follower_id <> f1.followee_id ORDER BY user_a, user_b;

-- different-timestamp-only
SELECT DISTINCT f1.follower_id AS user_a, f1.followee_id AS user_b
FROM follows f1 JOIN follows f2 ON f2.follower_id = f1.followee_id AND f2.followee_id = f1.follower_id AND f2.followed_at <> f1.followed_at
WHERE f1.follower_id < f1.followee_id ORDER BY user_a, user_b;
```

Wrong: a pair is mutual when "user A follows user B, and user B follows user A"; time plays no
part. Using "who followed first" to keep one row of the two misses a pair whose two follows carry
the same `followed_at`. No test has such a pair.

**Fix (both)**: new `tests/09-same-second-follow-back.sql`:

```sql
-- name: Followed back in the same second
-- checks: Two users whose follows were logged at the very same second are still a mutual pair; when each follow happened doesn't matter.
INSERT INTO follows VALUES
    (4081, 4082, '2025-05-01 12:00:00'),
    (4082, 4081, '2025-05-01 12:00:00'),
    (4083, 4084, '2025-05-02 08:30:00'),
    (4084, 4083, '2025-05-03 19:45:10'),
    (4085, 4081, '2025-05-01 12:00:00');
```

Reference: `4081, 4082` and `4083, 4084`. Both candidates return only `4083, 4084`.

### C-8. 0034 `count-distinct-start-times` — real, Low

```sql
-- as the reference, with the streak length written as
COUNT(DISTINCT started_at) AS streak_length
```

Wrong: `streak_length` is "the number of matches in the streak", and the statement itself allows
two of a player's matches to "share a start time". Test 09 has a win and a loss at one start
time, never two wins.

**Fix**: new `tests/11-two-wins-same-start.sql`:

```sql
-- name: Two wins with the same start time
-- checks: Two of a player's wins that started at the same moment are two matches of the streak, not one.
INSERT INTO seasons VALUES
    (2501, '2025-01-01 00:00:00', '2025-04-01 00:00:00'),
    (2502, '2025-04-01 00:00:00', '2025-07-01 00:00:00'),
    (2503, '2025-07-01 00:00:00', '2025-10-01 00:00:00');

INSERT INTO matches VALUES
    (801101, '2025-05-10 20:00:00'),
    (801102, '2025-05-10 20:00:00'),
    (801103, '2025-05-10 20:30:00'),
    (801104, '2025-05-11 20:00:00'),
    (801105, '2025-05-11 20:30:00');

INSERT INTO match_players VALUES
    (801101, 3901, 'win'),
    (801102, 3901, 'win'),
    (801103, 3901, 'win'),
    (801104, 3901, 'loss'),
    (801104, 3902, 'win'),
    (801105, 3902, 'win'),
    (801105, 3901, 'left_early');
```

Reference: `3901, 3, 2025-05-10 20:00:00, 2025-05-10 20:30:00` then
`3902, 2, 2025-05-11 20:00:00, 2025-05-11 20:30:00`. The candidate gives 3901 a length of 2.

### C-9. 0039 `leg-cap-seven` — real, Low

```sql
WITH RECURSIVE routes AS (
    SELECT to_depot_id AS depot_id, ARRAY[1, to_depot_id] AS path, 1 AS legs, hours::numeric AS total_hours FROM trunk_links WHERE from_depot_id = 1
    UNION ALL
    SELECT l.to_depot_id, r.path || l.to_depot_id, r.legs + 1, r.total_hours + l.hours FROM routes r JOIN trunk_links l ON l.from_depot_id = r.depot_id WHERE r.legs < 7 AND l.to_depot_id <> r.path[cardinality(r.path) - 1]
)
SELECT DISTINCT ON (depot_id) depot_id, legs, total_hours, array_to_string(path, ' > ') AS route FROM routes WHERE depot_id <> 1 ORDER BY depot_id, total_hours, legs, path;
```

Wrong: a route "never visits a depot twice"; nothing limits its legs. The trap
`depth-cap-instead-of-visited` caps at 5 and is caught by test 04 (6 legs), but any cap from 6 to
10 passes. With 12 depots and hubs a route can have 11 legs, and a cap of 11 or more is
equivalent to the visited check (a walk with a loop is never quicker), so one 11-leg test closes
the whole family.

**Fix**: new `tests/10-eleven-legs.sql`:

```sql
-- name: A route through every depot and hub
-- checks: The quickest route to hub 12 calls at all eleven other depots and hubs first (11 legs, 5.5 hours) and beats the direct 9.0-hour link: no cap on legs below the size of the network.
INSERT INTO trunk_links VALUES
    (1, 2, 0.5),
    (2, 3, 0.5),
    (3, 4, 0.5),
    (4, 5, 0.5),
    (5, 6, 0.5),
    (6, 7, 0.5),
    (7, 8, 0.5),
    (8, 9, 0.5),
    (9, 10, 0.5),
    (10, 11, 0.5),
    (11, 12, 0.5),
    (1, 12, 9.0),
    (12, 1, 1.0);
```

Reference: depot *n* gets *n* − 1 legs and (*n* − 1) × 0.5 hours along the chain, ending
`12, 11, 5.5, 1 > 2 > 3 > 4 > 5 > 6 > 7 > 8 > 9 > 10 > 11 > 12`. The candidate stops at depot 8
and gives `12, 1, 9.0, 1 > 12`.

### C-10. 0039 `float-hours` — real, Low

```sql
-- as the reference, with the anchor's total written as
hours::float8 AS total_hours
```

Wrong: "on a tie, the fewest legs; if still tied, compare the depot ids". Float sums of the same
decimals in a different order can differ in the last bit, so a true tie on hours is decided by
rounding noise. Every `hours` in the tests is a multiple of 0.5, which floats hold exactly. (The
grader accepts the float column: `7` matches `7.0`.) Unusual, since the column is already
`numeric`.

**Fix**: new `tests/11-tenths-of-an-hour.sql` (hours stay inside the 0.5 to 12.0 range of
`problems/_domains/logistics.md`, which doesn't restrict them to half hours):

```sql
-- name: Hours in tenths
-- checks: Two three-leg routes to depot 4 both take exactly 2.4 hours (0.5 + 0.6 + 1.3, in either order), so the smaller depot ids win; hours must be added exactly, not as floating point.
INSERT INTO trunk_links VALUES
    (1, 2, 0.5),
    (2, 3, 0.6),
    (3, 4, 1.3),
    (1, 6, 1.3),
    (6, 5, 0.6),
    (5, 4, 0.5);
```

Reference: `4, 3, 2.4, 1 > 2 > 3 > 4`. The candidate gives `1 > 6 > 5 > 4`
(0.5 + 0.6 + 1.3 is 2.4000000000000004 as a float, 1.3 + 0.6 + 0.5 is 2.4).

### C-11, C-12. 0041 `timed-means-positive`, `coalesce-zero-timed` — real, Low

```sql
-- timed-means-positive
SELECT properties->>'source' AS source, COUNT(*) AS searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int > 0) AS timed_searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events WHERE event_type = 'search' GROUP BY 1;

-- coalesce-zero-timed
SELECT properties->>'source' AS source, COUNT(*) AS searches,
       COUNT(*) FILTER (WHERE COALESCE((properties->>'latencyMs')::int, 0) > 0) AS timed_searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events WHERE event_type = 'search' GROUP BY 1;
```

Wrong: only "a JSON `null`, or no `latencyMs` key at all, means the search was **not timed**". A
latency of 0 (an instant, cached result) is a latency. No test has a 0.

**Fix (both)**: new `tests/07-zero-latency.sql`:

```sql
-- name: A latency of 0
-- checks: A search that took 0 ms (as a number or as the string "0") is timed and not slow; only JSON null or a missing key means not timed.
INSERT INTO events VALUES
    (71, 51, 'search', 'web',     '2024-10-07 09:00:00', '{"source": "toolbar", "latencyMs": 0, "resultCount": 3}'),
    (72, 51, 'search', 'web',     '2024-10-07 09:00:20', '{"source": "toolbar", "latencyMs": "0", "resultCount": 3}'),
    (73, 52, 'search', 'ios',     '2024-10-07 10:15:00', '{"source": "toolbar", "latencyMs": null, "resultCount": 0}'),
    (74, 52, 'search', 'ios',     '2024-10-07 10:16:30', '{"source": "quick_open", "latencyMs": 0, "resultCount": 1}'),
    (75, 53, 'search', 'android', '2024-10-07 11:40:00', '{"source": "quick_open", "latencyMs": 1000, "resultCount": 8}');
```

Reference: `toolbar, 3, 2, 0` and `quick_open, 2, 2, 1`. Both candidates give `toolbar, 3, 0, 0`
and `quick_open, 2, 1, 1`. If a 0 ms latency is judged not legal, this is untestable.

### C-13, C-14. 0041 `filter-by-source-key`, `filter-by-source-values` — real if another event type may carry `source`; Low

```sql
-- filter-by-source-key
SELECT properties->>'source' AS source, COUNT(*) AS searches, COUNT(properties->>'latencyMs') AS timed_searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events WHERE properties ? 'source' GROUP BY 1;

-- filter-by-source-values
SELECT properties->>'source' AS source, COUNT(*) AS searches, COUNT(properties->>'latencyMs') AS timed_searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events WHERE properties->>'source' IN ('toolbar', 'command_bar', 'quick_open') GROUP BY 1;
```

Wrong: "Other event types have their own properties… only `search` events count." Both find
searches by their properties and never look at `event_type`. In every test only search events
have a `source`. **Rests on `problems/_domains/product-analytics.md`**: it says search events
carry `source` and lists none for the other types, without forbidding it. If `source` is meant to
be search-only, this is untestable: skip.

**Fix (if legal)**: new `tests/08-source-on-other-events.sql`:

```sql
-- name: Other events with a source
-- checks: Only search events count, even when another event type carries a source key with one of the three entry points.
INSERT INTO events VALUES
    (81, 61, 'search',      'web', '2024-11-04 09:00:00', '{"source": "quick_open", "latencyMs": 310, "resultCount": 5}'),
    (82, 61, 'note_create', 'web', '2024-11-04 09:00:40', '{"source": "quick_open", "words": 0}'),
    (83, 62, 'search',      'ios', '2024-11-04 10:30:00', '{"source": "toolbar", "latencyMs": 1200, "resultCount": 2}'),
    (84, 62, 'app_open',    'ios', '2024-11-04 10:29:00', '{"source": "toolbar", "coldStart": true, "latencyMs": 2310}');
```

Reference: `quick_open, 1, 1, 0` and `toolbar, 1, 1, 1`. Both candidates give
`quick_open, 2, 1, 0` and `toolbar, 2, 2, 2`.

### C-15, C-16. 0034 `ends-minus-one-second`, 0038 `end-minus-one-second` — real, Low (the chunk 18 L7 class)

```sql
-- 0034 ends-minus-one-second: as the reference, with the season filter written as
WHERE m.started_at BETWEEN s.starts_at AND s.ends_at - INTERVAL '1 second'

-- 0038 end-minus-one-second: alt/self-join-at-each-start.sql with the join written as
ON o.viewer_id = s.viewer_id AND s.started_at BETWEEN o.started_at AND o.ended_at - interval '1 second'
```

Wrong: 0034 "up to its `ends_at` (not included)"; 0038 "running from `started_at` up to, but not
including, its end". Both pass because every test time is a whole second. Same family as the
`<= '… 23:59:59'` Lows chunk 18 chose to leave (0006, 0016, 0019, 0022, 0026, 0051);
recommended to treat these two the same way. If wanted, each needs one half-second row (and
half-second timestamps being legal in the gaming and streaming conventions):

`0034/tests/12-last-half-second.sql`

```sql
-- name: The last half second of the season
-- checks: A match that starts at 23:59:59.5 on the season's last day is still in season 2502; one at 00:00:00 is not.
INSERT INTO seasons VALUES
    (2501, '2025-01-01 00:00:00', '2025-04-01 00:00:00'),
    (2502, '2025-04-01 00:00:00', '2025-07-01 00:00:00'),
    (2503, '2025-07-01 00:00:00', '2025-10-01 00:00:00');

INSERT INTO matches VALUES
    (801201, '2025-06-30 23:59:58'),
    (801202, '2025-06-30 23:59:59.5'),
    (801203, '2025-07-01 00:00:00');

INSERT INTO match_players VALUES
    (801201, 3911, 'win'),
    (801202, 3911, 'win'),
    (801203, 3911, 'win');
```

Reference: `3911, 2, 2025-06-30 23:59:58, 2025-06-30 23:59:59.5`. The candidate gives a streak
of 1.

`0038/tests/11-half-second-overlap.sql`

```sql
-- name: Overlap of half a second
-- checks: A play that starts half a second before another ends overlaps it.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (95, 'basic');
INSERT INTO plays VALUES
    (951, 95, 'tv',     '2025-03-01 20:00:00',   60),
    (952, 95, 'mobile', '2025-03-01 20:00:59.5', 600);
```

Reference: `95, basic, 1, 2, 2025-03-01 20:00:59.5`. The candidate returns no rows.

## Correct answers (28, no test needed)

None is worth an `alt/` except possibly C-34 (a quite different method). The change from the
reference is shown; the full SQL is in `_hunt/`.

| Id | Problem | Candidate | Form | Why it is right |
|---|---|---|---|---|
| C-17 | 0031 | `dedup-then-count-two` | `DISTINCT` rows, `LEAST`/`GREATEST`, `HAVING COUNT(*) = 2` | a self-follow folds to one row |
| C-18 | 0031 | `distinct-on-then-join` | `DISTINCT ON (follower, followee)`, self-join, `a <= b` and not the same user | same pairs |
| C-19 | 0032 | `count-distinct-levels` | `levels_below` = `COUNT(DISTINCT depth)` | no level can be skipped |
| C-20 | 0032 | `walk-all-filter-late` | walks through leavers, filters `left_on IS NULL` when counting | "a current employee's manager is always a current employee" |
| C-21 | 0033 | `not-in-raw` | `NOT IN` on the raw table for the already-follows check | same exclusion |
| C-22 | 0033 | `rank-then-filter-two` | ranks counts of 1 too, cuts to 3, then keeps `>= 2` | lower counts rank last |
| C-23 | 0033 | `raw-table-self-kept` | raw table with `COUNT(DISTINCT)`, self-follow rows never dropped | a self-follow only leads to U or to accounts U already follows |
| C-24 | 0034 | `keys-over-all-seasons` | streak keys over every season, count only the 2502 wins | a key never mixes two streaks |
| C-25 | 0034 | `lag-flag-first-row-null` | `LAG(result) <> 'win'` (NULL on the first match) | the opening streak is streak 0, still its own group |
| C-26 | 0034 | `tie-by-first-match` | earliest of equal streaks by `first_match_at` | two streaks can't start at the same second without three same-second matches |
| C-27 | 0035 | `float-lift` | float division, `::numeric` before `ROUND` | shortest-text cast keeps the halves (as A-15) |
| C-28 | 0036 | `float-percentage` | the same, for `single_event_pct` | same |
| C-29 | 0037 | `debit-only-starts` | a spell start must be a `debit` | amounts are positive: only a debit lowers the balance |
| C-30 | 0037 | `lag-default-zero` | `LAG(balance, 1, 0)` | the opening balance is "never negative", and only `>= 0` is tested |
| C-31 | 0038 | `null-as-zero` | `COALESCE(seconds_watched, 0)`, no filter | its end sorts before its start, so it never adds (chunk 18 note) |
| C-32 | 0038 | `range-frame-per-instant` | `SUM(delta) OVER (… ORDER BY at)`, default frame | nets each instant, like `alt/net-change-per-instant` |
| C-33 | 0039 | `origin-filtered-at-end` | Northgate not on the path; routes through it dropped at the end | a detour through Northgate is never part of a kept route |
| C-34 | 0040 | `minute-grid` | `generate_series` per slot, distinct minutes, runs of consecutive minutes | slots sit on whole minutes |
| C-35 | 0040 | `no-day-partition` | `PARTITION BY provider_id` only | chunk 18 L8 |
| C-36 | 0040 | `numeric-minutes` | no `::int` on the minutes | the grader compares numbers by value |
| C-37 | 0040 | `order-start-no-id` | window ordered by `starts_at` only | slots with one start always share a block |
| C-38 | 0041 | `empty-string-untimed` | also treats `''` as untimed | the statement allows only digits, null or no key |
| C-39 | 0041 | `lower-source` | `lower(properties->>'source')` | sources are lower case |
| C-40 | 0041 | `null-source-dropped` | adds `source IS NOT NULL` | "`source`… is always there" |
| C-41 | 0041 | `slow-over-one-second-rounded` | `latency / 1000 >= 1` (integer division) | the same test |
| C-42 | 0042 | `arrow-cast-weight` | `(parcel->'weight_kg')::numeric` | this Postgres casts a JSON null to SQL NULL |
| C-43 | 0042 | `float-weights` | weights as `float8` | float columns compare within the tolerance |
| C-44 | 0042 | `fragile-not-false` | `parcel->>'fragile' <> 'false'` | a missing key is NULL, so not counted |

## Untestable (22)

Wrong in principle, but the row that would show it is ruled out by the statement or by
`problems/_domains/`, or no data can show it. Recommended: skip all; one optional explanation
line (below the table).

| Id | Problem | Candidate | Change from the reference | Why no test |
|---|---|---|---|---|
| C-45 | 0031 | `no-order-by` | no `ORDER BY` | the merge join / `Unique` plan returns sorted rows; the tables have no statistics, so the plan doesn't change with the data (passes reversed too) |
| C-46 | 0031 | `group-no-order` | `alt/group-by-pair` with no `ORDER BY` | `COUNT(DISTINCT)` forces a sorted group plan |
| C-47 | 0031 | `order-user-a-only` | `ORDER BY user_a` | same as C-45 |
| C-48 | 0033 | `no-order-by` | no final `ORDER BY` | the window's sort already orders by user, count, id |
| C-49 | 0033 | `order-user-only` | `ORDER BY user_id` | same |
| C-50 | 0033 | `order-by-count` | `ORDER BY user_id, followed_by_count DESC` | same |
| C-51 | 0036 | `no-order-by` | no final `ORDER BY` | the ordered-set aggregate forces a sorted group plan |
| C-52 | 0037 | `no-order-by` | no final `ORDER BY` | `DISTINCT ON` output is already in account order |
| C-53 | 0037 | `first-negative-no-id-tie` | first dip by `ORDER BY account_id, posted_at` | rows reach `DISTINCT ON` in the window's (`posted_at`, `txn_id`) order |
| C-54 | 0038 | `no-order-by` | no final `ORDER BY` | passes with the viewers inserted in descending order as well (tried in the scratch copy) |
| C-55 | 0040 | `order-provider-only` | `ORDER BY provider_id` | the group plan sorts by provider and day |
| C-56 | 0030 | `season-by-dates` | `finished_at` from July to September 2025 instead of `season_id = 2503` | seasons are quarterly and 2503 is that quarter (also far-fetched: the statement gives no dates) |
| C-57 | 0034 | `hard-coded-season-dates` | `started_at >= '2025-04-01' AND < '2025-07-01'`, no `seasons` | the conventions fix 2502 to those dates |
| C-58 | 0034 | `date-level-season` | compares `started_at::date` with the season's dates | seasons start at midnight |
| C-59 | 0037 | `unmatched-as-an-account` | `LEFT JOIN accounts`, `COALESCE(opening_balance, 0)` | a NULL-account row is "a payment the bank received", so a credit: the NULL group never goes below zero |
| C-60 | 0038 | `hard-coded-limits` | `CASE v.plan WHEN 'basic' THEN 1 …` instead of `plans` | the conventions fix the three limits |
| C-61 | 0039 | `padded-text-tie-break` | final tie on a text route with two-digit, zero-padded ids | ids stop at 12 |
| C-62 | 0041 | `event-type-like` | `event_type LIKE 'search%'` | no other event type starts with `search` |
| C-63 | 0041 | `slow-by-digit-count` | slow when `length(latency text) >= 4` | digits with no leading zero or sign |
| C-64 | 0042 | `group-by-name` | `MIN(depot_id)`, `GROUP BY d.name` | the eight depot names are fixed and distinct |
| C-65 | 0042 | `total-rounded-two` | `ROUND(total, 2)` | weights have at most two decimals |
| C-66 | 0042 | `zero-weight-as-unweighed` | `NULLIF(weight, 0)` | weights are 0.1 to 30.0 |

C-59 and C-60 rest on the finance and streaming conventions as quoted; if an unmatched **debit**
is legal, C-59 becomes real (Low) and one NULL-account debit row catches it.

Optional line for `explanation.md` → Common mistakes in 0031, 0033, 0036, 0037, 0038 and 0040
(C-45 to C-55): "Leaving out the final `ORDER BY` (or its last column) happens to pass, because
the grouping or window step already sorted the rows; only `ORDER BY` guarantees the order."

## Far-fetched (9): skip

| Id | Problem | Candidate | Change from the reference | Would need |
|---|---|---|---|---|
| C-67 | 0030 | `positive-points-only` | `AND points > 0` | a player whose only 2503 runs scored 0 |
| C-68 | 0031 | `text-id-compare` | `follower_id::text < followee_id::text` | user ids of different lengths |
| C-69 | 0036 | `hms-fields-no-days` | length from the interval's HOUR, MINUTE and SECOND fields | a session over 24 hours long (49 or more events, none over 30 minutes apart) |
| C-70 | 0038 | `min-watch-one-minute` | `seconds_watched >= 60` | a play under a minute that makes the peak |
| C-71 | 0039 | `tie-by-first-stop` | final tie by `path[2]` only | a tie whose first difference is at the third depot or later |
| C-72 | 0039 | `tie-by-last-hop` | final tie by the depot before the destination | same |
| C-73 | 0039 | `tie-by-sum-of-ids` | final tie by the smaller sum of ids | same |
| C-74 | 0041 | `smallint-cast` | `::smallint` | a latency above 32,767 ms |
| C-75 | 0042 | `shipments-by-pickup-time` | `COUNT(DISTINCT s.picked_up_at)` | two shipments from one depot picked up in the same second |

C-71 to C-73: in test 06 every tie on hours and legs differs at the second depot. Nobody would
write these tie-breaks, so nothing is proposed.

## Clean

No problem is fully clean (each has at least one passing candidate), but nothing judged real
passed in 0030, 0032, 0033, 0036, 0037, 0040 or 0042:

- 0030: 16 candidates, 14 caught; the 2 that pass are untestable or far-fetched.
- 0032: 15 candidates, 13 caught; the 2 that pass are correct.
- 0033: 14 candidates, 8 caught; the 6 that pass are correct or untestable.
- 0036: 15 candidates, 12 caught; the 3 that pass are correct, untestable or far-fetched.
- 0037: 14 candidates, 9 caught; the 5 that pass are correct or untestable.
- 0040: 14 candidates, 9 caught; the 5 that pass are correct or untestable.
- 0042: 16 candidates, 9 caught; the 7 that pass are correct, untestable or far-fetched.

Caught only by the generated test (the fixed tests alone would let them through; no action
needed while the generated tests stay): 0029 `highest-click-id`, `no-tie-break`,
`tie-by-campaign`, `max-time-max-id`; 0030 `order-position-only`; 0032 `depth-cap-ten`,
`group-by-name`; 0033 `excludes-followers-of-user`, `rank-no-tie-break`; 0034
`order-length-only`; 0037 `order-by-day-then-id`, `min-id-at-min-time`.

## Group 5 seeds

- 0040 "blocks across days can't happen" (L8): re-run as `no-day-partition`; still passes, and
  is still a correct answer (C-35). No change.
- 0035 exact-versus-rounded lift sort (L3) is no longer a seed: the trap `sorts-by-exact-lift`
  and test 11 hold it. The second L3 note (total counted from `order_items`) still passes: C-3.
- 0038 "1-second plays dropped" (a chunk 18 surviving mutant): the wider `min-watch-one-minute`
  also passes; far-fetched (C-70).
- No other group 5 item is in this block.

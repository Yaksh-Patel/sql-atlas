## Approach

Shortest paths in a small network are a **recursive CTE** that lists every route, followed by an
ordinary pick of the best one per destination.

1. **Anchor**: one row per link out of Northgate, with the visited depots as an array
   `ARRAY[1, to_depot_id]`, one leg, and its hours. Cast `hours::numeric` here: the recursive
   part produces sums of type `numeric`, and Postgres refuses a recursive CTE whose column types
   differ between the two parts (`numeric(4,1)` vs `numeric`).
2. **Recursive step**: join each route to the links leaving its last depot and extend it, but
   only to a depot that is not on the route yet:

   ```sql
   WHERE l.to_depot_id <> ALL (r.path)
   ```

   This is what makes the recursion finish on a network with loops: every step adds a new depot,
   so no route can be longer than the number of depots. Because Northgate is in the path from the
   start, no route ever comes back to it.
3. **Pick one route per depot** in the order the statement gives. An `int[]` compares element by
   element as numbers, so the path itself is the final tie-break:

   ```sql
   SELECT DISTINCT ON (depot_id) … ORDER BY depot_id, total_hours, legs, path
   ```

4. Turn the array into the route text with `array_to_string(path, ' > ')`.

Listing every simple route is exponential in general, which is fine for a dozen depots. For a real
network you would use a proper shortest-path algorithm (Dijkstra) in application code or an
extension such as pgRouting.

## Common mistakes

- **Treating links as two-way.** Adding each link's reverse lets a parcel travel against a lorry
  that only runs one way: it reaches depots that only send lorries towards Northgate, and finds
  "shortcuts" over return trunks that run in the other direction.
- **Leaving Northgate out of the visited path.** If the path starts at the first stop, a loop
  such as `1 > 2 > 4 > 1` is accepted and Northgate shows up as a destination.
- **A leg cap instead of a visited check.** Without a visited check the recursion never ends, and
  a cap like `legs < 5` makes it stop, but it also throws away legitimate routes that need more
  legs. In the long-chain test the quickest route to depot 7 has six one-hour legs, and the capped
  query returns the slow direct link instead.
- **Checking for loops with `LIKE` on the route text.** `route NOT LIKE '%2%'` is false for
  `1 > 12`, so depot 2 looks visited when only hub 12 is. Compare whole ids: an array with
  `<> ALL`, or the text padded with spaces on both sides before searching for `' 2 '`.
- **Fewest legs first.** A breadth-first idea ("the first route found is the best") ranks by
  legs before hours, so a single slow link beats several quick ones.
- **Breaking the last tie on the route text.** Text compares character by character, so
  `'1 > 10 > 7'` sorts before `'1 > 2 > 7'`. Order by the integer array instead.
- **Off by one on legs.** `cardinality(path)` counts depots, not links: a direct link has two
  depots on its path and one leg.

## In an interview

Say up front how you stop the recursion on a cyclic graph (the visited array) and why that also
bounds its depth. Mention that with positive hours the quickest route never repeats a depot
anyway, so the visited check changes no answer; it is there so the recursion terminates, and it
is far tighter than a leg cap.

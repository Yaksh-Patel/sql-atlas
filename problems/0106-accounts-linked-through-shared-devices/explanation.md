## Approach

This is a graph problem: accounts are the points, and a shared device draws a line between two
of them. The groups are the graph's **connected components**, and a recursive CTE can find them.

1. **Links.** Join `device_logins` to itself on `device_id` and keep pairs of different
   accounts. The join naturally gives both directions, (3008, 3012) and (3012, 3008), and
   `DISTINCT` removes the copies made when two accounts share more than one device. The
   `b.player_id <> a.player_id` condition is what leaves out accounts that share nothing.
2. **Reach.** Start every linked account at itself, then repeatedly add the accounts linked to
   one it already reaches:

```sql
SELECT r.start_id, l.linked_id
FROM reach r
JOIN links l ON l.account_id = r.reached_id
```

3. **Stop.** Links run both ways and go round in circles, so this step can always produce more
   rows: 3001 reaches 3006, which reaches 3001 again, and so on. With `UNION` Postgres removes
   every row it has already produced, and the recursion ends at the first step that finds
   nothing new. For that to work, the row must hold only `(start_id, reached_id)`: a hop
   counter or a path in the row makes every row new, and the query never ends.
4. **Name.** Each start account now has one row per account in its group, itself included, so
   `MIN(reached_id) ... GROUP BY start_id` is the group's smallest id.

The same walk works on `device_logins` directly, account to device to account, without a table
of links: join the reached account's logins to every login on the same device.

In a real system this runs over millions of accounts, and the walk from every account repeats
the same work once per member (a group of `k` accounts makes `k²` rows). Connected components
at scale are found with a union-find in application code or a graph engine; in SQL the walk is
fine for groups of tens of accounts, as here.

## Common mistakes

- **`UNION ALL`.** It keeps every row, so the walk goes back and forth along the same links
  forever; the query never finishes (the browser stops it after a few seconds). Capping it with
  a hop counter, `WHERE hops < 4`, makes it finish but cuts long chains short: in a chain of
  seven accounts, the far end never reaches the smallest id six links away.
- **Links stored one way.** Keeping each pair once, smaller id first, and walking only upwards
  looks tidy, but 3008 and 3002 are linked only through 3012, which is larger than both, so
  neither walk reaches the other.
- **No recursion.** The smallest id among an account and its direct partners is right for a
  shared console, and wrong as soon as a group is a chain: links of links are part of the group.
- **Accounts linked to themselves.** Without `b.player_id <> a.player_id` every login pairs
  with itself, and every account, sharing or not, comes back as a group of one.

## In an interview

Say early that the links have cycles and must be followed in both directions, and that this is
why the recursive part uses `UNION`. Then mention the cost: the walk from every account is
quadratic per group, so for a large graph you'd name the method (union-find, or label
propagation: give each account its id, then repeatedly take the smallest label among its
neighbours until nothing changes) and run it outside a single SQL query.

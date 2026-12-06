## Approach

Keep only the `search` events and group them by the entry point, pulled out of the JSON as text
with `->>`. Each count is then an ordinary aggregate over a value from `properties`:

```sql
COUNT(properties->>'latencyMs') AS timed_searches,
COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
```

`->>` does three useful things at once here. It turns a missing key and a JSON `null` into the
same SQL NULL, which `COUNT(expr)` skips and which never passes a filter. It returns the digits
of both `1450` and `"1450"` as the text `1450`, so one cast handles numbers and strings alike. And
for `source` it returns `toolbar` without the JSON quotes.

## Common mistakes

- **Comparing text with text.** `properties->>'latencyMs' >= '1000'` compares strings character
  by character: `'950'` is "greater" than `'1000'` because `9` comes after `1`. Cast to a number
  first.
- **Comparing jsonb with `->`.** `properties->'latencyMs' >= '1000'` compares jsonb values. That
  works for JSON numbers, but jsonb puts every string below every number, so `"1450"` is never
  slow.
- **Testing for the key.** `properties ? 'latencyMs'` is true when the key is there with a `null`
  value, so it counts unmeasured searches as timed. `properties->'latencyMs' IS NOT NULL` has the
  same problem: the result is the jsonb value `null`, which isn't an SQL NULL.
- **Grouping by `properties->'source'`.** That column is jsonb and prints as `"toolbar"`, quotes
  included.
- **Getting the key's case wrong.** `properties->>'latencyms'` raises no error; it just returns
  NULL for every row, so nothing looks timed.
- **Dropping untimed searches in `WHERE`.** They still count in `searches`, and an entry point
  whose searches were all untimed must still appear with zeros.

## In an interview

Say how you'd treat the messy values before writing the query: a number sent as a string, a JSON
`null`, a missing key. Event properties usually come from several app versions at once, and
"cast with `->>` and treat NULL as unknown" is a choice worth stating out loud.

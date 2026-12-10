## Approach

The questions aren't columns, they're keys inside each response, and different responses have
different keys. So first turn every response into one row per key, then group by the key:

```sql
CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value)
```

Each row is one question shown to one customer, which makes `COUNT(*)` per key the `shown`
count. A version that never had a question simply produces no row for it, so it can't drag the
rate down.

`jsonb_each_text` does the type work for the answered count. It returns JSON `null` as an SQL
NULL and every other value as plain text: `""` becomes `''`, `5` becomes `'5'` and `false`
becomes `'false'`. One condition then rules out every kind of skip:

```sql
COUNT(*) FILTER (WHERE btrim(a.value) <> '') AS answered
```

`btrim` turns `"   "` into `''`, and a NULL fails the comparison (NULL `<>` anything is not
true), so nulls, empty strings and all-space strings are left out, while a rating, a word or
`false` is kept. The rate is the same filtered count divided by `COUNT(*)`, with `100.0` so the
division happens in decimals.

## Common mistakes

- **`jsonb_each` with `value IS NOT NULL`.** Without `_text`, the value is `jsonb`. A JSON
  `null` is then the jsonb value `null`, which is not an SQL NULL, and `""` is the jsonb string
  `""`, whose text form is two quote characters. Every skip counts as answered.
- **Checking only for `''`.** Version 3 sends a skipped text box as a string of spaces, and
  `'   ' <> ''` is true. Trim first.
- **`COUNT(value)` as the answered count.** It skips JSON nulls (they're SQL NULL after
  `jsonb_each_text`) but counts `""` and `"   "`.
- **Every question against every response.** Building the list of questions and pairing it with
  all responses counts a version 1 response as having been shown `would_recommend`. A missing key
  means not shown, not skipped.
- **`* 100` instead of `* 100.0`.** `answered * 100 / shown` is integer division in Postgres, so 2
  of 3 is `66`, and `ROUND` only adds a `.0`.
- **Filtering skips in `WHERE`.** Then `shown` only counts answers, every rate is `100.0`, and a
  question nobody answered vanishes. Keep all the rows and filter inside the count.

## In an interview

Ask what "skipped" looks like in the data before counting. Survey and form tools rarely agree:
one version sends `null`, another an empty string, another leaves the key out, and each one needs
a different test. Saying out loud that a missing key means "not asked" and a `null` means "asked,
not answered" shows you've thought about the denominator, which is where rate questions usually
go wrong.

## Approach

Turn each URL into its tag with one expression, then group by it. A regular expression with a
capture group says exactly what the tag is:

```sql
COALESCE(LOWER(substring(landing_url FROM '[?&]utm_campaign=([^&#]+)')), '(untagged)')
```

Read the pattern left to right. `[?&]` insists that the parameter starts right after the `?` or
an `&`, so `orig_utm_campaign=` can't match. `utm_campaign=` is the name. `([^&#]+)` captures
everything up to the next `&`, the `#` that starts the fragment, or the end, so the position of
the parameter doesn't matter. `substring(… FROM pattern)` returns the captured group, or NULL
when there is no match; `LOWER` folds the cases together, and `COALESCE` turns the NULL into the
`(untagged)` label. `GROUP BY 1` then groups by that whole expression.

Without regular expressions, `split_part` works too if you cut the URL in the right order: drop
the fragment, keep the query string, put an `&` in front of it, and split on `'&utm_campaign='`.

## Common mistakes

- **Matching the name anywhere.** `LIKE '%utm_campaign=%'`, or splitting on `'utm_campaign='`,
  also finds `orig_utm_campaign=`. On a shared link that parameter usually comes first, so the
  click is credited to the campaign that was shared, and a link with only `orig_utm_campaign`
  gets a tag it doesn't have.
- **Stopping only at `&`.** The tag is usually the last parameter, and then the next character
  can be `#`: the tag becomes `fern-friday#care-guide`, a separate group.
- **Reading the first parameter.** `split_part(query, '&', 1)` assumes `utm_campaign` comes
  first. The order of parameters is up to whoever built the link.
- **No `LOWER`.** `Spring-Bulbs` and `spring-bulbs` stay two rows.
- **No `COALESCE`.** Untagged clicks are grouped under NULL instead of `(untagged)`.
- **`regexp_matches` in the select list.** Unlike `regexp_match`, it returns a set of rows, and
  for a URL with no match that set is empty, so the click quietly vanishes from the counts.

## In an interview

Say that parsing URLs with string functions relies on assumptions about their format (no
encoded characters such as `%26`, each parameter once), and that a real pipeline would parse the
UTM parameters once, when the click is stored, into their own columns.

## Approach

Clean first, compare second. Once every row has its clean number, "shared" is an ordinary
`GROUP BY` with a count of distinct accounts.

Cleaning is two `regexp_replace` calls. The inner one deletes every separator; the bracket
expression lists them, and the `'g'` flag makes it replace every match instead of only the first.
The outer one is anchored with `^`, so it only ever rewrites the start of the number:

```sql
regexp_replace(regexp_replace(phone_number, '[ ().-]', '', 'g'),
               '^(\+44|0044|0)', '+44') AS clean_number
```

Then `WHERE clean_number <> ''` removes the blanks in one go: an empty or all-space number
cleans to `''`, and a NULL number stays NULL, which `<>` doesn't keep either. Last,
`HAVING COUNT(DISTINCT user_id) > 1` keeps the numbers on two or more accounts.

Because every number is a prefix followed by exactly 10 digits, there's a shortcut: keep only
the digits and take the last ten with `right(…, 10)`. It only works because the statement
promises that shape; with real-world data you would check the shape first.

## Common mistakes

- **No `'g'` flag.** `regexp_replace` replaces only the first match unless you pass `'g'`, so
  `07700 900 350` keeps its second space and no longer matches `07700-900-350`. It's easy to
  miss, because numbers with a single separator come out right.
- **`replace` for the spaces only.** `replace` swaps one exact string. Removing spaces leaves the
  hyphens, dots and brackets behind, so `0161-496-0802` and `0161 496 0802` stay different.
- **Forgetting dots or brackets.** A pattern like `'[ -]'` handles the common cases and misses
  `(020) 7946 0815` and `0161.496.0974`.
- **Checking for `0` before `0044`.** In a `CASE`, the first matching branch wins, and `0044…`
  also starts with `0`. Test the longer prefixes first, or let one anchored pattern handle all
  three. (In a Postgres regular expression, alternatives joined with `|` prefer the longest
  match, so `^(\+44|0044|0)` takes all of `0044`.)
- **`COUNT(*)` instead of `COUNT(DISTINCT user_id)`.** One account confirming its number twice is
  two rows, so it looks shared, and a shared number reports too many accounts.
- **Dropping NULLs but not empty strings.** `WHERE phone_number IS NOT NULL` keeps `''` and
  `'   '`, which clean to `''` and appear as a blank number that several accounts "share".

## In an interview

Ask what the canonical form is before writing any SQL: which country rules apply, whether an
extension or a `(0)` after `+44` can appear, and whether blanks mean "unknown" or "removed".
Then say you'd store the clean number in its own column (or an expression index) so the check
doesn't re-clean every row on every query.

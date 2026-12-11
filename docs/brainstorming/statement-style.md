# Statement style (chunk 16, approved by Yaksh 2026-12-11)

Drafted 2026-12-11 from Yaksh's asks: statements read too heavy, take long to get through, and
sometimes give the code away. **Approved 2026-12-11**: the length targets as drafted, and **a
worked example in every statement**. The rules now live in CONTENT.md §2 (rules 2 and 7), which
is the version to follow. This file keeps the reasons and the worked rewrite. Chunk 17 rewrites
every statement and hint to match.

**Where we are (measured 2026-12-11):** statement length (words, output table included) has a
median of 239 for Easy, 304 for Medium and 354 for Hard; the longest is 659. **106 of 107**
statements have SQL in them (`ORDER BY …`, `ROUND(…, 2)`, `INTERVAL '30 days'`, `<=`, `NULLIF`
and so on).

## The rules

**Goal:** a solver reads the statement in about a minute and knows exactly what to return,
without being told how to write it.

1. **Shape.** Four short parts, in this order:
   - **Context: 2–3 sentences.** Who wants the answer and why, so the data makes sense. No
     backstory beyond that.
   - **Data notes:** only facts the solver can't see in the schema or the sample, and only
     when they change the answer ("a NULL status means no scan has come in yet"). One line
     each where possible.
   - **The task:** one sentence.
   - **The output:** the columns table (name, meaning) plus one line on grain and order.
2. **No SQL in the statement.** Names are fine in backticks: tables, columns, output columns
   and literal values (`delivered`). Not allowed: clauses, expressions, functions or
   operators (`ORDER BY …`, `ROUND(…)`, `NULLIF`, `COALESCE`, `INTERVAL '30 days'`, `<=`,
   `::date`). Say it in words instead.
3. **Order in words, naming the columns.** "Order by `revenue`, highest first, then by
   `product_id`." / "Order by `month`, earliest first." / "Row order doesn't matter."
4. **Rounding, types and NULLs in words.**
   - Rounding: "rounded to 2 decimal places".
   - Types: "a date, not a timestamp".
   - NULLs: "blank (NULL) when the campaign was never shown".
5. **Define, don't warn.** State what the answer means, positively ("a campaign's rate covers
   all its days together: total clicks over total impressions"). Don't name the trap ("not
   the average of daily rates") or the technique ("use a LEFT JOIN"). Warnings belong in the
   hints and the explanation.
6. **Keep it precise.** Every rule the hidden tests check must still be in the statement, in
   words, or shown in the sample: windows and their edges, tie-breaks, what counts and what
   doesn't. Shorter must not mean ambiguous. If two careful readers could get different
   answers, the statement is wrong.
7. **Hints: 1–3, from a nudge to almost the answer.** Hints 1 and 2 are words only (names in
   backticks are fine). **Only the last hint may show SQL:** the line or two that carry the
   idea, never the whole query. The Solution tab's explanation is unchanged: it may quote key
   lines, as CONTENT rule 8 says.
8. **Length targets** (words, output table included): Easy about 150, Medium about 200, Hard
   about 280. These are targets, not hard caps: a problem with many edge rules may run over
   rather than drop a rule (rule 6 wins).

## Worked example: 0094 (Easy)

**Before:** 239 words. It has the formula with `100 × …` and `ROUND(…, 2)`, and it names the
trap ("**not** the average of the daily rates"). The middle hint also has SQL (`LEFT JOIN`).

**After** (about 135 words):

> Brightfern's marketing team compares campaigns by **click-through rate** (CTR): the share of
> ad views that ended in a click.
>
> `daily_ad_stats` has one row per campaign per day: that day's `impressions` (times shown) and
> `clicks`. A paused day can have a row with 0 and 0. A campaign that never went live has no
> rows.
>
> A campaign's CTR covers all its days together: its total clicks over its total impressions,
> as a percentage. For example, 275 clicks over 15,500 impressions is 1.77.
>
> | Column | Meaning |
> |---|---|
> | `campaign_id` | the campaign (names can repeat, so each id is its own row) |
> | `name` | its name |
> | `impressions` | total impressions; 0 if it has no rows |
> | `clicks` | total clicks; 0 if it has no rows |
> | `ctr_pct` | CTR, rounded to 2 decimal places; blank (NULL) if it was never shown (no rows, or only days with 0 impressions). Shown but never clicked is 0. |
>
> One row per campaign in `campaigns`. Row order doesn't matter.

**Hints after:**
1. Work out each campaign's rate once, from its two totals.
2. Postgres divides whole numbers as whole numbers (140 over 10,000 gives 0). Campaigns with no
   rows still need a row, so start from `campaigns`.
3. `ROUND(100.0 * SUM(s.clicks) / NULLIF(SUM(s.impressions), 0), 2)`: NULLIF turns a zero total
   into NULL, so the division gives NULL instead of an error.

## How chunk 17 applies it (after approval)

- Rewrite only the statement body and the `hints` in each `problem.md`. Data, tests,
  solutions, traps, titles and explanations are untouched, so every build gate holds as it is.
- Parallel Opus 5.5 writers, a block of problems each, run 2–3 at a time (the spend limit).
  Each writer lists every rule it moved into the sample or reworded, so the review can check
  that nothing the tests depend on was lost.
- The rewritten statements then go to chunk 18 (the Fable 5.2 hostile review).

## Decided (Yaksh, 2026-12-11)

- Length targets: Easy about 150 / Medium about 200 / Hard about 280, as drafted.
- **Every statement gets one worked example**, not only the ones with an easy-to-misread rule.

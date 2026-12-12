---
id: 90
slug: page-load-median-and-p90
title: Page load at the median and 90th percentile
difficulty: easy
categories: [percentiles, aggregation, nulls]
domain: product-analytics
ordered: false
hints:
  - Work per release. A median is not an average; one very slow load pulls the average up but barely moves the median. Postgres has ordered-set aggregates that compute a percentile straight from a group's values.
  - There are two percentile functions. The continuous one interpolates between neighbouring values; the discrete one always returns one of the values. Both skip NULLs, while a count of all rows doesn't, so the timeouts are the difference between two counts.
  - "ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY load_ms))::numeric, 1): the percentile comes back as double precision, and ROUND with a number of places needs a numeric."
added: 2026-12-10
---

Fieldnote's web team checks that no release made the app slower to open, by its **median** and
**90th percentile** load time.

Each row of `page_loads` is one opening of the app. A blank (NULL) `load_ms` is a **timeout**:
count it on its own and leave it out of the percentiles.

Percentiles interpolate: with a release's n timed loads sorted fastest first, the p-th percentile
sits at position 1 plus p times (n minus 1), and a position between two loads takes that share of
the gap. For example, loads of 500, 600, 700, 800, 900 and 2,000 ms have a median of 750.0
(position 3.5) and a 90th percentile of 1450.0 (position 5.5).

| Column | Meaning |
|---|---|
| `release` | the release |
| `timed_loads` | its loads with a `load_ms` |
| `timeouts` | its loads that timed out |
| `median_ms` | the median of its timed loads in ms, rounded to 1 decimal place |
| `p90_ms` | the 90th percentile of its timed loads, rounded the same way |

One row per release with at least one load; one whose loads all timed out has blank (NULL)
percentiles. Row order doesn't matter.

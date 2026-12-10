---
id: 90
slug: page-load-median-and-p90
title: Page load at the median and 90th percentile
difficulty: easy
categories: [percentiles, aggregation, nulls]
domain: product-analytics
ordered: false
hints:
  - "Group by release. A median is not an average: one very slow load pulls the average up but barely moves the median. Postgres computes percentiles with ordered-set aggregates: `… WITHIN GROUP (ORDER BY load_ms)`."
  - "There are two: `PERCENTILE_CONT` interpolates between neighbouring values, `PERCENTILE_DISC` always returns one of the values. Both skip NULLs, but `COUNT(*)` doesn't."
  - "ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY load_ms))::numeric, 1): the percentile comes back as double precision, and ROUND with a number of places needs a numeric."
added: 2026-12-10
---

Fieldnote's web team ships a new release of the web app every couple of weeks and wants to check
that none of them made the app slower to open. Averages hide what most people feel, so they look
at the **median** load time and at the **90th percentile** (the slow end most users still hit
now and then).

Each row in `page_loads` is one time the web app was opened. `release` is the version that was
served (such as `5.4.1`), and `load_ms` is how long the page took to become usable, in
milliseconds. When a page hadn't loaded after 20 seconds the browser gave up and `load_ms` is
NULL: that's a **timeout**. Timeouts are counted on their own and left out of the percentiles
completely (they are not 0 ms, and not 20,000 ms).

For each release, take its timed loads (`load_ms` not NULL) and compute two **continuous
(interpolated) percentiles**. Sort the release's n timed loads from fastest to slowest; the p-th
percentile sits at position 1 + p × (n − 1) in that list, counting from 1. When the position falls
between two entries, interpolate linearly: for position 4.6, take the 4th value plus 0.6 of the gap
to the 5th. So the median (p = 0.5) of an even number of loads is the mean of the middle two, and
the 90th percentile (p = 0.9) of six loads sits at position 5.5.

Round both percentiles to 1 decimal place with `ROUND(…, 1)` (for example `1120.0` or
`1723.7`).

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `release` | the release |
| `timed_loads` | number of loads of this release that have a `load_ms` |
| `timeouts` | number of loads of this release with `load_ms` NULL |
| `median_ms` | the median of the timed loads, in ms, rounded to 1 decimal place |
| `p90_ms` | the 90th percentile of the timed loads, in ms, rounded to 1 decimal place |

Return one row per release that has at least one load, timed or not. A release whose loads all
timed out still gets a row, with `timed_loads` `0` and NULL for both percentiles. Row order doesn't
matter.

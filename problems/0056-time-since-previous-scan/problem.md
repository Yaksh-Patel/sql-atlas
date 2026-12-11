---
id: 56
slug: time-since-previous-scan
title: Time since a parcel's previous scan
difficulty: easy
categories: [lag-lead, window-functions, dates]
domain: logistics
ordered: false
hints:
  - "For each scan you need one value from another row: the same parcel's scan just before it. A window function can look back one row."
  - "Look back within each parcel only, in time order. `scan_id` is not in time order, so it can't be what you sort by, but it can settle a tie. Subtracting one timestamp from another already gives the interval."
  - "scanned_at - LAG(scanned_at) OVER (PARTITION BY parcel_id ORDER BY scanned_at, scan_id). LAG is NULL on a parcel's first row."
added: 2026-12-09
---

Tarnway Logistics scans every parcel each time it changes hands. The tracking team wants to see
how long each parcel waited between one scan and the next.

Handheld scanners upload their scans in batches, and `scan_id` is given out on upload, so it
doesn't follow `scanned_at`.

For every scan, give the time since the **same parcel's previous scan**: its latest earlier
scan. If two scans of a parcel share a `scanned_at`, the one with the smaller `scan_id` counts as
earlier, so the other's gap is `00:00:00`. For example, a parcel scanned at 09:00 on 1 June and
again at 11:15 on 3 June has a gap of `2 days 02:15:00` on its second scan and none on its first.

| Column | Meaning |
|---|---|
| `scan_id` | the scan |
| `parcel_id` | the parcel scanned |
| `scanned_at` | when it was scanned |
| `since_previous` | the time since the parcel's previous scan, as an interval in days, hours, minutes and seconds (a long wait is `40 days 01:00:00`, never months, and not a number of seconds); blank (NULL) for a parcel's first scan |

One row per scan. Row order doesn't matter.

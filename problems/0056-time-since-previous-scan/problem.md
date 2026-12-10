---
id: 56
slug: time-since-previous-scan
title: Time since a parcel's previous scan
difficulty: easy
categories: [lag-lead, window-functions, dates]
domain: logistics
ordered: false
hints:
  - For each scan you need one value from another row, the same parcel's scan just before it. A window function can look back one row.
  - The window has to start again for every parcel and run in time order. `scan_id` is not in time order, so it can't be what you sort by, but it can settle a tie.
  - LAG(scanned_at) OVER (PARTITION BY … ORDER BY …) is NULL on a parcel's first row, which is exactly what its first scan needs. Subtracting one timestamp from another gives an interval.
added: 2026-12-09
---

Tarnway Logistics scans every parcel each time it changes hands: when it is collected, at each
depot and sorting hub it passes through, and when it goes out on a van. The tracking team wants
to see how long each parcel waited between one scan and the next.

Each row of `parcel_scans` is one scan of one parcel at one location, at the moment
`scanned_at`. Handheld scanners upload their scans in batches when they get a signal, and
`scan_id` is given out on upload, so **`scan_id` is not in time order**: a scan taken at 10:20
can have a higher id than one taken at 11:45.

For every scan, report the time since the **same parcel's previous scan**, the latest earlier
scan of that parcel. Scans of other parcels don't matter. A parcel's first scan has no previous
scan, so its gap is NULL (not zero). If two scans of the same parcel have the same `scanned_at`,
the one with the smaller `scan_id` counts as the earlier one, so the other's gap is `00:00:00`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `scan_id` | the scan |
| `parcel_id` | the parcel scanned |
| `scanned_at` | when it was scanned |
| `since_previous` | `scanned_at` minus the parcel's previous `scanned_at`, as an `interval`; NULL for the parcel's first scan |

`since_previous` is compared as Postgres prints an interval made by subtracting two timestamps:
days, then hours, minutes and seconds, for example `02:15:00` or `1 day 03:00:00`. A long wait
stays in days (`40 days 01:00:00`), never months. Not a number of seconds or hours.

Return one row per scan. Row order doesn't matter.

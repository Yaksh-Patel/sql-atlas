---
id: 41
slug: slow-searches-by-entry-point
title: Slow searches by entry point
difficulty: easy
categories: [json, aggregation, nulls]
domain: product-analytics
ordered: false
hints:
  - Pull each key out of `properties` as text (the double-arrow operator does that). Keys are case-sensitive, so it's `latencyMs`, with a capital M. A missing key and a JSON `null` both come out as an SQL NULL.
  - Text compares character by character, so the text 950 sorts after the text 1000. Turn the latency into a whole number before comparing it, and remember that counting an expression skips NULLs.
  - "`COUNT(properties->>'latencyMs')` for the timed searches, and `COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000)` for the slow ones."
added: 2026-12-06
---

Fieldnote's search team thinks search feels slower from some places in the app than others. A
search starts from one of three entry points: `toolbar`, `command_bar` or `quick_open`.

`events.properties` is `jsonb`. For a `search` event it looks like
`{"source": "toolbar", "latencyMs": 420, "resultCount": 6}`:

- `source`, the entry point, is always there.
- `latencyMs` is how long the search took, in whole milliseconds. An old web build stores it as
  a JSON string of digits (`"1450"`), which means the number 1450. A JSON `null`, or no
  `latencyMs` key at all, means the search was **not timed**.

Other event types have their own properties, some with a `latencyMs` too; only `search` events
count. A search is **slow** when its latency is 1000 ms or more.

For example, `toolbar` searches with latencies of 420, 960, `null`, no key and 2750 give 5
searches, 3 timed and 1 slow.

| Column | Meaning |
|---|---|
| `source` | the entry point, as plain text (`toolbar`, not `"toolbar"`) |
| `searches` | the number of its searches, timed or not |
| `timed_searches` | how many of them have a latency |
| `slow_searches` | how many of them are slow |

One row per entry point with at least one search, even if none was timed (its counts are then
0). Row order doesn't matter.

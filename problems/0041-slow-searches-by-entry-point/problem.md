---
id: 41
slug: slow-searches-by-entry-point
title: Slow searches by entry point
difficulty: easy
categories: [json, aggregation, nulls]
domain: product-analytics
ordered: false
hints:
  - "`->>` pulls a key out of a jsonb value as text. Keys are case-sensitive: the key is `latencyMs`, with a capital M."
  - Text compares character by character, so `'950' >= '1000'` is true. Cast the latency to a number before comparing it, and remember that `COUNT(expr)` skips NULLs.
  - "COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches"
added: 2026-12-06
---

Fieldnote's search team thinks search feels slow from some places in the app more than others.
Every search can be started from one of three entry points: the `toolbar`, the `command_bar` or
`quick_open`.

Each row in `events` has a `properties` column (`jsonb`) with details that depend on the event
type. For `search` events it looks like this:

```json
{"source": "toolbar", "latencyMs": 420, "resultCount": 6}
```

- `source` is the entry point, always present on a search.
- `latencyMs` is how long the search took, in whole milliseconds. It isn't always there, and not
  always a number:
  - Some web events from an old build store it as a JSON **string** of digits, such as
    `"latencyMs": "1450"`. Treat that as the number 1450.
  - When the app couldn't measure the search it sends `"latencyMs": null`, and older builds leave
    the key out entirely. Both mean the search is **not timed**.

Other event types (`app_open`, `note_create`, …) have their own properties, and some of them also
have a `latencyMs` key. Only `search` events count.

A search is **slow** when its latency is 1000 ms or more.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `source` | the entry point, as `text` (`toolbar`, not `"toolbar"`) |
| `searches` | number of searches from this entry point, timed or not |
| `timed_searches` | number of those searches that have a latency (not missing, not JSON `null`) |
| `slow_searches` | number of searches with a latency of 1000 ms or more |

Return one row per entry point that has at least one search, even if none of its searches were
timed (its two counts are then `0`). Row order doesn't matter.

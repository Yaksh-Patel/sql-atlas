# Chunk 21c: a tighter problem list (critique #8)

Built 2026-12-12, alongside the workspace rebuild (another agent; it owned `build/`, port 4173
and the Playwright runner). Desktop only, light and dark. Everything from 21b's row rework is
kept: two categories + "+n" with its tooltip, the hover accent bar, muted solved titles, the
`(0 rows)` empty state, and the row stagger/flip.

## What changed

**`src/routes/problems/+page.svelte`**
- No "PRACTICE" kicker. The h1 is 32 px (`2rem`, was 2.4rem) and shares a line with the solved
  summary, which is now a slim 40 px strip on the right: `35 / 107 solved`, a 120 px
  `DifficultyBar`, then `Easy 12/36  Medium 14/40  Hard 9/31`. Still a card (`--card-depth`), still
  `aria-label="Your progress"`, still `.summary .big` for the count (two e2e specs read it).
- One toolbar line: search · Easy/Medium/Hard · Category · Domain · Status · Sort · Random. All
  controls are 36 px (were 38); chips and triggers lost a little padding. Search is
  `flex: 1 1 220px; min-width: 220px`, so it takes what the filters leave; below that the filter
  group wraps as a unit, which happens at 1024 px (line 1: search + difficulty, line 2: the rest).
  Placeholder shortened to "Title, number or concept" (the label stays "Search problems"; the old
  text was cut off at 250–280 px).
- Sort: the select sizes to the chosen option (`field-sizing: content`; Firefox/Safari fall back
  to the widest option, still one line at 1280 unfiltered) and uses the filter triggers' chevron
  instead of the native arrow, which sat flush against the text. Hover turns its border accent
  like the triggers.
- The "107 problems" count moved into the table header's left cell (over the status and #
  columns). It is outside `role=table` (a table may only hold rows), absolutely placed over the
  head row, and still the page's only live region (`[data-shown]`, `aria-live="polite"`). Shown
  `107 problems` or, filtered, `9 of 107` with the number in accent; read "9 problems of 107"
  (the word is visually hidden). The `#` header text is now visually hidden ("Number") because
  the count occupies that cell.
- The active-filter row (chips, "all categories" hint, Clear all) only exists while something
  is filtered, so an unfiltered list starts straight under the toolbar. It slides open/closed
  (`slide`, 160 ms via `ms()`; instant on the first paint so a filtered link doesn't animate on
  load). Removing the last chip still hands focus to search: the outgoing row is inert, and
  `removeChip` now skips chips inside an inert ancestor, not just inert chips.
- Rows 44 px (were 50); head row 36 px (was 40). Page top padding 30 px (was 52).

**`src/lib/components/MultiSelect.svelte`** (used only by the list page; grep-checked): trigger
36 px tall, padding 0 11/13 px, gap 7 px, to match the toolbar.

**`e2e/problem-list.spec.ts`**: new test "a compact top…": no kicker; h1 and summary on one line;
the eight controls on one line at 1280×800; the count inside the header row, left of the Title
column, reading `107 problems`, then `n problems of 107` after picking Hard (hidden word
checked); no Clear all unfiltered, chip row + Clear all once filtered; table top < 240 px; rows
43–45 px; at 1024 the filters wrap to a second line while search and difficulty stay on the
first. Geometry is compared by centre lines with a few px of slack, not exact pixels. No other
spec asserted the old header text (`a11y.spec.ts` checks `[data-shown]`'s live attribute and its
parent, still true; `pages`/`progress` read `.summary .big`, kept).

Not touched: `filters.ts` (no logic change), tokens, DESIGN.md, the workspace, `problems/`,
STATUS.md.

## Measurements

Seeded 35/107 solved, dev server, measured by
`/private/tmp/claude-501/s/927736525878/scratchpad/21c-list/shoot.mjs` (same numbers in both
themes). "Rows" = fully visible rows; "filtered" = `?difficulty=easy,medium` (76 rows; before,
filtered and unfiltered had the same layout).

| Viewport | Table top before → after | Rows before → after (unfiltered) | Rows filtered, after |
|---|---|---|---|
| 1440×900 | 386 → **199** (235 filtered) | 9 → **15** (+6) | 14 (+5) |
| 1280×800 | 386 → **199** (235 filtered) | 7 → **12** (+5) | 12 (+5) |
| 1024×768 | 386 → **243** (279 filtered) | 6 → **10** (+4) | 9 (+3) |

Toolbar height: 88 → 36 px at 1440/1280, 88 → 80 px at 1024.

## Checks

- `npm test`: 625 passed (26 files), including `motion.test.ts` (the new `slide` goes through
  `ms()`) and the contrast test (`npx vitest run src/lib/styles`: 152 passed). The count's accent
  number sits on `--bg-alt`, a pair the contrast test already covers.
- `npm run -s check`: 0 errors in my files. At the time of the last run it reported 2 errors in
  `src/routes/problems/[slug]/+page.svelte` (the workspace agent's file, mid-rebuild).
- e2e not run (per the brief). Instead, against the dev server: a keyboard script
  (`check.mjs`, normal and reduced motion: chip removal focuses the next chip and then search,
  `/` → search, typing → `?q=`, Escape clears, Domain popover Enter/Tab/Space/Escape returns
  focus with `?domain=` set, Clear all → bare URL + focus on search, Sort → `?sort=title`, Tab
  order search → Easy → Medium → Hard → Category → Domain → Status → Sort → Random → first row)
  and axe WCAG 2.1 AA (`axe.mjs`: default, Category open + filtered, no match; both themes: no
  violations). The Sort select keeps a visible focus ring with `appearance: none`.

Screenshots: `/private/tmp/claude-501/s/927736525878/scratchpad/21c-list/before/` and
`/private/tmp/claude-501/s/927736525878/scratchpad/21c-list/after/`, named
`<theme>-<width>-<state>.png` with states `default`, `hover`, `filtered`, `empty`.

## For the main session

- **DESIGN.md, Layout rules** (suggested wording): "Problem list (chunk 21c): h1 (32 px) and the
  solved strip on one line; one 36 px toolbar line (search · difficulty chips · Category · Domain
  · Status · Sort · Random), the filter group wrapping below search at 1024; the active-filter
  row only while filtered; the count in the table header's left cell; rows 44 px." No new tokens.
- **PRODUCT.md**'s list mockup (lines ~58–70) still shows the old two-line toolbar with a
  "Difficulty ▾" dropdown and the always-on "Active:" row; worth redrawing.
- Run the full e2e suite: the new test in `problem-list.spec.ts` is unrun, as are the a11y walks
  on the list (the focus-ring walk, the chip-removal and popover tests).
- Still open, not in scope: at 1024 px long titles wrap to two lines (53 px rows), and category
  names truncate hard ("Conditional …"); the "+n" tooltip of the first row overlaps the header
  row on hover (as before). A narrower Domain column or a 1-line title clamp at < 1100 px would
  help.
- With several filters picked, a trigger's count badge widens it. Measured at 1280: Category +
  Domain + Status badges still fit on one line (search 221 px); add Sort = "Recently attempted"
  and the filter group wraps to a second line (the table moves down 44 px). In Firefox (no
  `field-sizing`, so the select is always as wide as its longest option) the wrap comes with two
  badges. Shorter sort labels ("Recent") would remove most of this, if wanted.

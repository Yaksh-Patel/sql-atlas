# Design

The site belongs to the same family as **yaksh-patel.github.io** and **ML Atlas**: same tokens,
same fonts, same light/dark behaviour. Copy the tokens; don't reinvent them.

## Source of truth

- Personal site: `Yaksh-Patel.github.io/assets/css/main.scss` (token block at the top).
- ML Atlas: `ml-guide-main/assets/style.css` (same palette; its README's *Design system* section
  has the layout, motion and component rules worth reusing).

Both repos are on GitHub, so this is available on any machine.

## Tokens (copied from the personal site, December 2026)

| Token | Light | Dark |
|---|---|---|
| `--bg` | `#f6f8f9` | `#0a0e10` |
| `--bg-alt` | `#eceff2` | `#0f1519` |
| `--surface` | `#ffffff` | `#12181c` |
| `--border` | `#dce3e8` | `#242e35` |
| `--border-soft` | `#e8edf1` | `#1a2227` |
| `--text` | `#0c1317` | `#e5ecef` |
| `--text-muted` | `#56676f` | `#94a3ac` |
| `--text-faint` | `#616d75` | `#75848b` |
| `--accent` | `#00786a` | `#33d6bb` |
| `--accent-hover` | `#005e53` | `#5ee2cb` |
| `--accent-soft` | `#e0f2ef` | `#0d2b28` |
| `--code-bg` | `#f1f4f6` | `#131a1f` |

Fonts: **Space Grotesk** (display), **IBM Plex Sans** (body), **JetBrains Mono** (code, editor,
result tables, metadata). Radii 6 / 10 / 16 px. Easing `cubic-bezier(.22, .61, .36, 1)`.

## Site tokens (decided in chunk 3)

The values live in `src/lib/styles/tokens.css`; `src/lib/styles/tokens.test.ts` checks every
pair below for WCAG AA in both themes (text ≥ 7:1 on page, cards and diff rows; everything else
≥ 4.5:1; difficulty and verdict pills also on a hovered `--bg-alt` row). Change a colour there and run `npm test`. Write colours as `#rrggbb` or `rgba()` so
the test can read them.

| Token | Light | Dark | Use |
|---|---|---|---|
| `--easy` | `#117036` | `#5bd68a` | A true green, kept apart from the teal accent by hue (test: ≥ 20°) |
| `--medium` | `#8c5600` | `#edb54a` | Amber |
| `--hard` | `#b32f33` | `#f2777a` | Rose |
| `--*-soft` | colour at 10% | colour at 13% | Pill backgrounds (`.pill--easy` etc. in `base.css`) |
| `--pass` / `--fail` / `--warn` | = easy / hard / medium | same | Verdicts; `.pill--pass` etc. |
| `--diff-missing-bg` | green 13% | green 16% | Expected row you didn't return |
| `--diff-extra-bg` | red 13% | red 16% | Row you returned that isn't expected |
| `--diff-changed-bg` | amber 13% | amber 16% | Same row, a cell differs |
| `--syn-*` | | | Editor and code: keyword purple, string amber, number cyan, function accent, operator red, punctuation muted, comment (italic) |
| `--syn-bracket-1/2/3` | `#2b5bd1` `#a63080` `#786200` | `#72a7ff` `#e67fcb` `#d6c15a` | Coloured brackets by depth (blue, magenta, gold); same contrast bars as the other syntax colours |
| `--star` | `#b07d00` | `#f5c542` | Bookmark star (chunk 12i), a graphic: 3:1 on surface, bg and bg-alt; kept apart from `--medium` |
| `--heat-0` … `--heat-4` | `--bg-alt`, then accent 28 / 52 / 76 / 100% over `--surface` | `#1f292f`, then the same mixes | Activity calendar (chunk 12j): empty day, then 4 shades by submissions. No contrast bar: the numbers are in the tooltip and the summary. Dark needs its own empty grey (`--bg-alt` is darker than a dark card) |
| `--indent-guide` / `--indent-guide-active` | `#d6dde2` / `#a3b0b8` | `#253037` / `#4b5b64` | Indentation guides, the cursor's block darker. Decorative: tested to show, and to stay below `--text-faint` |
| `--on-accent`, `--header-bg`, `--shadow`, `--header-h` | | | Text on accent buttons, translucent header, card shadow, 62 px header |
| `--card-depth` | hairline shadow `0 1px 2px` at 5% | `inset 0 1px 0` white at 5% | Every card at rest (chunk 21b): in dark a 1 px inner top highlight, since `--surface` barely separates from `--bg` |
| `--lift`, `--lift-shadow` | `-2px`, a soft drop shadow | the same, plus the inner highlight | A hovered tile or card (see *Motion*) |
| `--hero-glow` | accent at 8% | accent at 8% | A radial glow behind the one hero surface per screen (home's Continue tile) |
| `--pane-border`, `--pane-depth` | `#d5dde3`; a hairline plus a soft drop shadow | `#263139`; the inner top highlight plus a deep shadow | The workspace's three pane cards (chunk 21c) |
| `--pass-glow`, `--on-pass` | pass at 16%; `#ffffff` | pass at 20%; `#05110f` | Accepted (chunk 21c): the glow behind the ring, and text on a solid `--pass` test pill (contrast-tested) |
| `--dur-feedback`, `--dur-entry`, `--ease-spring` | 160 ms, 240 ms, `cubic-bezier(.34,1.56,.64,1)` | | Motion tiers (see *Motion*) |

The syntax colours follow ML Atlas's Prism theme (keywords **purple**, not accent), slightly
darkened in light mode to pass 4.5:1 on `--code-bg`. Colour is never the only signal: the diff
view also marks rows with + / − / ~ (chunk 7 designs it).

Fonts are self-hosted from `@fontsource-variable/*` (Space Grotesk, IBM Plex Sans + italic,
JetBrains Mono), not Google Fonts: no third-party request, and the CSS family names end in
`Variable` (the tokens list the static names as fallbacks).

**Theme toggle:** two states (light/dark), following the OS until the user picks one, stored as
`{"theme": …}` in `sql-atlas:v1:prefs` (`src/lib/prefs.ts`; the no-flash script in `app.html`
reads the same key, checked by a test). Switching grows the new theme as a circle from the
button (View Transitions; instant where unsupported or under reduced motion).

**Placeholder brand:** "SQL Atlas" in JetBrains Mono with "SQL" in the accent, beside an
inner-join Venn mark in the personal site's dark tile. Final mark in chunk 11.

## Layout rules

- Theme is resolved by an inline script in `<head>` before first paint (no flash), defaulting to
  the OS setting, toggle in the header, stored in `sql-atlas:v1:prefs`.
- **Two widths, one rule** (chunk 21d): every app page (home, problems, plans, a plan, progress)
  uses `.wrap`: `--wide` (1180 px) with 28 px side padding, so content is 1124 px wide and starts
  at the same x on all of them (moving between pages never moves the left edge). `.wrap--read`
  (`--read`, 720 px) is only for prose: About and the 404. The workspace is full width. Two-column
  app pages use 20–28 px gutters; inside a card, sizes follow the card (container units, `1fr`
  calendar weeks) rather than the viewport.
- Progress (chunk 21d): a 5 / 12 + 7 / 12 grid (`minmax(0, 5fr) minmax(0, 7fr)`, 20 px gap).
  Row 1: the rings card (four rings sized by `cqi`, so they fit at 1024) beside the Activity
  card, whose 53 week columns fill its width (2 px gaps below a 760 px card, 3 px above).
  Row 2: Recent submissions (two lines a row: title, then verdict pill · tests · when) beside
  By topic (two columns filled top to bottom; label and count over a 6 px bar; long labels wrap,
  never cut). The topic rows share out any spare height so neither card ends in a gap. Then
  **Your data**: the three back-up tools in a row and the Start over strip (text left, typed
  confirm and button right).
- Plan page (chunk 21d): the intro and steps at the left, the summary card (ring, difficulty
  mix, next step, Continue) at the right (`clamp(280px, 31%, 360px)`), sticky under the header;
  it comes first in the DOM after the intro, so Tab reaches Continue before the steps. Steps hang
  on a **rail**: a 2 px line through a 20 px node per step (solved: filled `--pass` with a ✓ in
  `--on-pass`; attempted: `--warn` ring, left half filled; untouched: hollow faint ring; the next
  step: an `--accent` ring with a dot and one soft pulse). The line below a solved step is
  `--pass`. Nodes are `aria-hidden`; the status text stays and is right-aligned. Solved titles
  are `--text-muted`; the difficulty pill is hidden when the whole plan is one difficulty;
  section headings carry `solved / steps` at the right.
- List page: content max width ~1180 px (the personal site's `--wide`). Since chunk 21c: h1
  (32 px) and the solved strip on one line; one 36 px toolbar line (search · difficulty chips ·
  Category · Domain · Status · Sort · Random), the filter group wrapping below search at 1024; the
  active-filter row only while filtered; the shown count in the table header's left cell; rows
  44 px. The table starts ~200 px from the top at ≥ 1280.
- Workspace: full width, full height below the header; panes never scroll the page, each pane
  scrolls itself. Minimum pane widths: left 320 px, right 420 px; editor and results at least
  120 px tall. Sizes are fractions saved in `prefs.panes` (with focus mode) and clamped to those
  minimums on use. Splitters (`Splitter.svelte`): drag, arrow keys (Shift = bigger steps),
  Home/End, Enter or double-click to reset. The site header goes full width on the workspace.
- Workspace depth (chunk 21c): the three panes (problem, editor, results) are cards on `--bg`:
  `--radius`, 1 px `--pane-border`, `--pane-depth`, 8 px from the window's edges and 8 px
  apart. The gutters are the splitters: nothing shows at rest but the gap, a grip fades in on
  hover, and a drag or keyboard focus draws a 2 px accent line down the gutter with an accent
  grip (the focus ring). The hit area is the gutter plus 3 px over each card's edge (14 px).
  Run / Submit are the results card's footer (`--surface-2`, a `--border-soft` rule above).
  The problem and results cards clip to their corners; the editor card doesn't (the settings
  menu may hang below a short editor), so its toolbar and CodeMirror round their own.
- Results growth (chunk 21c): when a failed Submit or the custom test's editor arrives and the
  results card is under 55% of the right column, the splitter eases to 45 / 55 (260 ms); a Run
  or Accepted grows it only when the panel overflows, and only as far as it needs. Never below
  the editor's text plus two lines (`SqlEditor.neededHeight()`), never after the user moved
  that splitter in this browser session (`sessionStorage`), and never saved to `prefs.panes`
  (the next problem starts from the user's own split). "Maximise results" (a chevron at the
  right of the results tab bar, `aria-pressed`) shrinks the editor to its 120 px minimum.
- Verdict header (chunk 21c, `Verdict.svelte`): one row with the title (Space Grotesk 20 px)
  and the test strip at its right; the strip stays in place from "Running test 3 of 7…" to the
  verdict. A failure then has the test and the reason on one line, and "What it checks" on one
  muted line (a "more" button when it's cut) with **Run on this test** / **Copy to custom test**
  as small ghost buttons at its right; their help sentence is each button's `title` and hidden
  text for screen readers. The diff starts about 120 px below the results tab bar; its "Show
  only differing rows" sits in the "Your output" header bar, the reason's hint under the diff.
  Desktop only: below 1024 px or on touch-only devices, the "built for desktop" notice replaces
  the workspace by CSS media query (no flash). PRODUCT.md → Supported devices.
- Result tables: mono font, sticky header, numbers right-aligned, NULL shown as a faint `NULL`
  chip (never an empty cell), horizontal scroll with edge fades (ML Atlas `.xs-l/.xs-r` idea).
  `ResultTable.svelte`: first 200 rows with a row-count footer; the scroller is focusable. The
  Run output drops the footer (unless rows were cut) and shows "4 rows · 12 ms" at the right of
  the results tab bar instead (chunk 21b).
- Problem list rows (chunk 21b): at most two categories (the filtered ones first) and a "+n"
  chip whose tooltip lists them all on hover or focus (screen readers get the rest as text);
  solved titles in `--text-muted`.
- Statements and explanations: `.prose` (`src/lib/styles/prose.css`).
- Progress bars by difficulty: one shared `DifficultyBar.svelte` (chunk 12g), used by the
  problems page summary, the plan tiles and home's Study plans tile. Segments left to right are
  Easy → Medium → Hard, each that level's solved count over the whole total, filled with `--easy`
  / `--medium` / `--hard` on a `--bg-alt` track; 6 px (`md`) or 4 px (`sm`), `aria-hidden` (the
  numbers beside it carry the meaning). Difficulty labels next to it use the same tokens as the
  pills; counts use tabular figures.
- Focus (chunk 11): every focusable element shows the accent ring from `:focus-visible` in
  `base.css`; never remove an outline without a replacement. Replacements in use: a splitter's
  line and grip turn accent (line 2 px), the editor draws a 1 px accent frame while focused, and
  the reset field uses a `--fail` ring. Scrollable regions (result tables, SQL blocks, tab panels)
  are focusable so the keyboard can scroll them. Run and Submit results reach screen readers as
  one polite line (`[data-announce]`, wording in `src/lib/verdict.ts`); the results panels are
  not live regions. `e2e/a11y.spec.ts` runs axe (WCAG 2.1 AA) on every page and state in both
  themes and walks each page with Tab.

## Motion

Lively, not busy (Yaksh prefers an expressive UI over a plain one). All of it is off under
`prefers-reduced-motion`: CSS motion through the block at the end of `base.css`, Svelte
transitions through `ms()` in `src/lib/motion.ts`.

**Tiers** (tokens in `tokens.css`, easing `--ease` unless named):
- *Feedback*, `--dur-feedback` (160 ms): hover colours, the hover lift, the problem-list row's
  accent bar, tooltips, the tab underline (180 ms). Never longer than 180 ms.
- *Entry*, `--dur-entry` (240 ms) with staggers of 16–60 ms: a revealed hint or solution,
  empty-state queries, result rows (shorter: 160 ms each, 16 ms apart), the home tile's mini
  rings (a 600 ms draw, 60 ms apart; drawing is slower than entering). Nothing the user is
  waiting on takes more than about 400 ms in total.
- *Celebration*: up to 1.2 s, once, never blocking a click (Accepted).
- Pane moves the app makes (results growing, Maximise) ease over 260 ms.
- Arrivals that should feel physical (a ✓ disc popping in) use `--ease-spring`.
- Pane drags and typing never animate.

**Rules in use:**
- List rows stagger in on first load; filter changes animate rows out and in (Svelte `flip`).
- Progress rings and counts count up; rings and bars always draw.
- Plan steps (chunk 21d): rows rise 6 px and fade in, 280 ms, 22 ms apart (capped at the 11th
  row, so the whole list is in by ~500 ms); a solved node's ✓ pops in with the spring; the next
  step's node pulses once (900 ms, after the rows; decorative, blocks nothing). The component
  sets `animation: none` for all three under reduced motion (base.css's block alone would keep
  the stagger's delays).
- Run/Submit: button turns into a progress state; test results tick in one by one. A fresh Run
  result's first 12 rows fade up 16 ms apart (`ResultTable`'s `enter`).
- **Accepted** (chunk 21c), inside a `--pass-soft` card with a `--pass-glow` behind the ring:
  a 72 px ring draws round (500 ms) and its tick follows (300 ms, spring), with one soft
  ripple; "Accepted" (28 px) springs in (0.9 → 1, 320 ms, `--ease-spring`); "7 / 7 tests
  passed · 19 ms" counts up (400 ms, `src/lib/countup.ts`; hidden from screen readers, which
  get the plain line); the test pills flip edge-on to solid `--pass` 40 ms apart; the problem
  bar's status chip springs to ✓ Solved with a ripple. A problem's **first** solve also throws
  36 confetti pieces (`Confetti.svelte`, `aria-hidden`, `pointer-events: none`) from the ring
  up over the editor and down across the right column, fluttering, all done by 1.2 s.
  Re-submits get everything but the confetti and the chip pop. Next problem and the buttons are
  clickable from the first frame. Under reduced motion all of it is still.
- **Hover lift** (chunk 21b): tiles and cards that are links (home's tiles and topic cards, the
  plan tiles) rise by `--lift` (2 px) with `--lift-shadow` and an `--accent-line` border, and
  their → nudges 3 px right; a press settles them back. Table rows don't lift: they get a tint
  and a 2 px accent bar at the left (the problem list).
- **Tab strips** (chunk 21b, `src/lib/tabstrip.ts`): one underline slides to the selected tab
  (180 ms) and the new panel fades in (120 ms). Before hydration each tab draws its own
  underline. A strip that overflows fades at the edge that has more; the workspace's left strip
  uses 16 px between labels and swaps "Submissions" for "History" when its pane is under 480 px
  (a container query, so the accessible name follows the visible label).
- **Reveals** (chunk 21b): hidden content (unrevealed hints, the Solution gate) shows as a
  blurred stand-in of its shape (`src/lib/ghost.ts`: line lengths, keyword spots), never its
  text; the real text is only put in the page when revealed, and sharpens out of a blur
  (240 ms).

## Empty states

One voice, started by the 404 (chunk 21b, `ZeroRows.svelte`): the query that found nothing,
syntax-coloured on `--code-bg`, then a muted `(0 rows)` that arrives a beat later. The heading
and text beside it say what happened in plain words, so the query is `aria-hidden`. In use: the
404 (`… FROM pages WHERE path = '…'`), the problem list with no matches (the active filters as
a `WHERE` clause, `emptyQuery` in `filters.ts`) and a problem's empty Submissions tab. A ring
with nothing in it yet is drawn as a dashed track with a line saying how to start it (home's
progress tile on a first visit: "Solve one to start the ring").

## Brand

Placeholder in place (see *Site tokens*): mono wordmark plus a JOIN Venn mark in a dark tile, the
same mark as the favicon. Chunk 11's design pass decides the final mark.

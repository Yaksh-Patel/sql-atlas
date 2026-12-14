# Chunk 21d: data pages to the wide column (critique #6, #7, #9)

Built 2026-12-14 from items 6, 7 and 9 of `ui-critique.md`, approved as written with the owner's
notes (one wide container for every app page; Progress in two rows of two cards; a plan's steps
on a rail). Desktop only (checked at 1024×768, 1280×800, 1440×900), light and dark. Builds on
21b/21c: same tokens (`--card-depth`, `--dur-feedback`, `--dur-entry`, `--ease-spring`,
`--on-pass`), no new token. Rules are in `docs/DESIGN.md` (*Layout rules*, *Motion*); page
descriptions and mockups in `docs/PRODUCT.md` (*Study plans*, *Progress*).

Screenshots: `/private/tmp/claude-501/s/927736525878/scratchpad/ui-21d/` (`before/`, `after/`,
`after-reduced/`; `<theme>-<width>-<page>.png`, full page; `metrics.json` has each page's height
and h1 x). `shoot.mjs` takes them; `run.sh <dir> [--reduced]` starts a fresh preview, shoots and
stops it. Seed: 29/109 solved, a year of activity (127 active days), 11 recent submissions, SQL
basics at 3 solved + 1 attempted.

## What changed

**#6, one width.** There were already only two widths: `.wrap` (`--wide` 1180 px less 2 × 28 px
padding = 1124 px of content; home, problems, plans index) and `.wrap--read` (720 px). Progress
and the plan page dropped `wrap--read`; About and the 404 keep it. No third width. h1 left edge
at 1440 is now 158 px on home, problems, plans, a plan and progress (was 360 on the last two);
at 1024 it is 28 px everywhere (was 152). New e2e test checks it.

**#7, Progress** (`src/routes/progress/+page.svelte`, `ActivityCalendar.svelte`, `Ring.svelte`).
- No kicker (matching Problems and Plans). h1, the storage note, then a grid
  `minmax(0, 5fr) minmax(0, 7fr)`, 20 px gap, at every desktop width.
- Row 1: the rings card (the four rings sized with container units, `clamp(88px, 27cqi, 116px)`
  and `clamp(66px, 20.5cqi, 92px)`, so all four fit in a row at 1024) beside the Activity card.
  `Ring`'s `size` now also takes a CSS length (numbers still mean px; home unchanged).
- The calendar card fills its grid cell (flex column, the year centred in any spare height); its
  53 week columns were already `1fr`, so the year fills the width. To keep the squares as big as
  the 7/12 column allows: weekday column 2 → 1.65 rem, side padding 22 → 20 px, and gaps 2 px
  while the card is under 760 px wide (a container query; 3 px above). Cells: ~8.8 px at
  1280/1440, ~7 px at 1024.
- Row 2: Recent submissions beside By topic, on the same column lines as row 1. Recent rows are
  two lines (title across the card; then verdict pill, tests, and the time at the right), so
  long titles mostly fit a 5/12 column. By topic is two columns filled top to bottom
  (`grid-auto-flow: column`, rows = ceil(n/2)); each item is label and count over a 6 px bar,
  and long labels wrap instead of being cut. The topic grid shares out spare height
  (`align-content: space-between`) so the two cards end level.
- **Your data**: one section (h2) holding the three tool cards in a row, the note / transfer
  link, and Start over as a strip (h3; text at the left, the typed confirm and button at the
  right).
- Progress is still read only after mount; before it the rings show 0, the calendar's place is
  an empty card of the same height.

**#9, plan page** (`src/routes/plans/[slug]/+page.svelte`).
- Wide column, two columns: intro and steps at the left, the summary card
  (`clamp(280px, 31%, 360px)`) at the right, sticky 20 px under the header. The card is now
  vertical: ring + difficulty mix + bar on top, a rule, then the next-step line and Continue.
- The rail: a 2 px line from node edge to node edge (no fill needed under hollow nodes), 20 px
  nodes. Solved: `--pass` disc with a ✓ in `--on-pass` (pops in with the spring). Attempted:
  `--warn` ring, left half filled (◐). Untouched: a faint hollow ring. Next step: `--accent`
  ring with a 3 px dot and a faint halo, one pulse (900 ms, after the rows). The line below a
  solved step turns `--pass`, so a run of solved steps reads as a filled track. Nodes are
  `aria-hidden`; the status text is unchanged and now right-aligned.
- Solved titles `--text-muted`. The difficulty pill is hidden when the whole plan is one
  difficulty (SQL basics, the Hard set); the summary's mix still names it.
- Section headings carry `solved / steps` at the right (mono, `--pass` with a ✓ once the
  section is complete; screen readers hear "2 / 5 solved"). Untitled single-section plans have
  no heading, so no count (the summary has it).
- Rows rise 6 px and fade in, 280 ms, 22 ms apart, the delay capped at the 11th row (all in by
  ~500 ms). CSS animations on the prerendered rows, so they play on load and client navigation,
  not on hydration or progress changes. All three animations are `none` under reduced motion
  (set in the component: base.css's block shortens durations but keeps the stagger delays).

## Judgment calls

- **Row 2 order: Recent (left) | By topic (right)**, not the critique's "By topic + Recent
  beside". Same 5|7 split as row 1, so the gutters line up down the page, and By topic needs
  the wider column for two columns of labels. DOM order follows (Tab: calendar → recent →
  topics).
- **Topic items are stacked (label · count over the bar)**, not inline label | bar | count: in
  a 7/12 column two inline columns leave ~150 px for labels and would cut "Pivoting &
  conditional aggregation" and others; stacked, labels get the full column and wrap at 1024.
- **Recent rows are two lines** for the same reason (5/12 is too narrow for pill + title +
  tests + time on one line).
- **Calendar cell size**: the approved 5/12 + 7/12 split caps the cells at ~8.8 px at 1440
  (the critique's "~10 px with 3 px gaps" needs a ~770 px card). Kept the approved split and
  won back what I could inside the card instead of narrowing the rings card.
- **Height**: 3,221 → 1,895 px at 1440×900 (this seed; footer included, −41%). The "≈1.5
  screens" target assumed one-line topic and submission rows; with the two-line rows above the
  page is ~2.1 screens including the 290 px footer (~1.75 without). I chose no truncation over
  the last 250 px.
- **Plan page Tab order**: the summary card sits after the intro and before the steps in the
  DOM, so Continue is the first stop after "All study plans", matching its top-right position.
  Used a `div`, not `<aside>` (a complementary landmark inside `main` breaks axe's
  best-practice `landmark-complementary-is-top-level`).
- **Next step that is also attempted** shows the accent "next" node (the status text says
  Attempted).
- Kept the plan page's "STUDY PLAN" kicker (out of scope; the back link and kicker label the
  page); dropped Progress's, which had no such role.

## Files touched

- `src/routes/progress/+page.svelte`: markup and styles (grid, cards, Your data).
- `src/routes/plans/[slug]/+page.svelte`: layout, rail, counts, pill rule, motion.
- `src/lib/components/ActivityCalendar.svelte`: fills its cell; narrower chrome; 2/3 px gaps.
- `src/lib/components/Ring.svelte`: `size` accepts a CSS length.
- `e2e/plans.spec.ts`: three tests at 1440 (summary beside steps, rail states, right-aligned
  status, muted solved titles, section counts incl. hidden "solved"; pill hidden on a
  one-difficulty plan; Tab reaches Continue before the steps).
- `e2e/progress.spec.ts`: one test at 1440 (two rows of two cards on shared column lines, the
  year filling its card, topics in two columns top to bottom, Your data last, Tab order
  calendar → recent → topics → Export).
- `e2e/pages.spec.ts`: one test (app pages share one left edge; About and 404 narrower).
- `docs/DESIGN.md`, `docs/PRODUCT.md`, this file.

Not touched: the workspace, the problem list, tokens, `problems/`, `static/data/`, `_w*/`,
`_hunt/`.

## Checks

- `npm run -s check`: 0 errors, 0 warnings (760 files).
- `npx vitest run`: 625 passed (26 files). No unit changes (layout only).
- `BASE_PATH=/sql-atlas npm run -s build:site`: OK.
- Targeted Chrome e2e (progress, plans, pages, a11y, activity): **55 passed**, axe green in
  both themes on progress (empty, with activity, reset armed), the calendar (seeded year) and
  the plan page (first visit, with progress). The first run caught a real bug: Svelte dropped
  the space in the hidden " solved" after a section count ("2 / 5solved"); now `{' solved'}`.
- Full Chrome e2e (`E2E_PREBUILT=1`): **469 passed, 1 failed** of 470, against a
  self-restarting preview (`serve-loop.sh`). The first full run lost `vite preview` to the
  sandbox's EPERM a few minutes in (436 connection-refused failures), as in 21b.
  The one failure is `submit.spec.ts:243` ("a failure has a compact header…"): title and strip
  centres 12.8 px apart vs < 6. It fails 1 in 3 when run alone too, it is in the workspace
  (untouched here; none of the changed components are used there), so it is a timing flake in
  21c's test (measured while the verdict animates). The first full run also had one axe hit
  in the workspace's "wrong answer" state (a string token on the error-line tint mid-fade,
  4.16:1); it passed in the targeted run before and in 6 repeats after.
- Motion checked from computed styles: steps `step-in 280ms`, delay capped at 220 ms; next node
  `node-pulse 900ms` after 320 ms; both `none` under reduced motion (`after-reduced/` shots).

## Open nits

- Calendar cells are small at 1024 (~7 px). A breakpoint that stacks row 1 below ~1180 px
  would give ~14 px cells at the cost of ~250 px of height; not done (the brief asked for the
  two columns).
- At 1024 three topic labels wrap to two lines, so By topic runs ~40 px longer than Recent.
- Recent submissions still cut the longest titles (e.g. "New subscriptions year to date
  against the same days…") at every width; the full title is one click away.
- The plan page's sticky summary leaves the right column empty below it on long plans
  (by design: it follows the scroll).
- `submit.spec.ts:243` is flaky (see *Checks*); worth a `toPass` retry or waiting for the
  verdict's animations in the workspace's own pass.
- Progress h1 is still 2.5 rem while Problems' is 2 rem (type scale is critique #13, not
  approved here).

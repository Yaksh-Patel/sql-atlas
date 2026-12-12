# Chunk 21c: the workspace (critique #1, #2, #5, #4, and #18)

Built 2026-12-12 from `ui-critique.md` (*Ranked issues* 1, 2, 5 and 4, in that order, with 18
riding on 1). Desktop only; light and dark; every animation off under `prefers-reduced-motion`.
21b's work (tab strips, run stat, hint reveal) is untouched. New rules are in `docs/DESIGN.md`
(*Site tokens*, *Layout rules*, *Motion*).

Screenshots are in `/private/tmp/claude-501/s/927736525878/scratchpad/21c/`: `before/` and
`after/`, named `<theme>-<width>-<state>.png` (1440×900, 1280×800, and 1024×768 for the initial
layout, a Run and a failed Submit). States: `initial`, `run-mid` / `run`, `fail-mid` / `fail` /
`fail-max` (after only), `pass-early` / `pass-mid` / `pass-late` / `pass`, `pass-again-early`
(a re-submit), `custom-empty` / `custom`. `shoot.mjs` takes them (`run.sh <dir>` starts a fresh
preview, shoots, stops it). `frames.mjs` records the Accepted moment at real speed through a
CDP screencast (`frames/`, contact sheet `sheet-light.png`); the `pass-early`/`-mid` stills slow
CSS through CDP, which doesn't slow the JS count-up, so read the motion from the frames.
`after-reduced/` repeats the Accepted and failure states under reduced motion.

## 1. The results card grows when it matters (critique #1, and #18)

Files: `src/routes/problems/[slug]/+page.svelte`, `src/lib/components/SqlEditor.svelte`
(`neededHeight()`).

- When a **failed Submit** (wrong, error) or the **custom test's editor** arrives and the
  results card is under 55% of the right column, the splitter eases to 45/55 over 260 ms
  (`.right.easing`: a transition on `grid-template-rows`, on only for that move, so drags and
  arrow keys never animate). The editor never drops below its text plus two lines
  (`view.contentHeight` + 2 line heights + the 44 px toolbar).
- **Deviation:** a **Run** or **Accepted** grows the card only when its panel overflows, and only
  by as much as it needs (still capped at 55%). Growing every Run to 55% moved the splitter for
  a 4-row result that already fit; Accepted fits at 1280×800 and above, so it doesn't move.
- Never after the user moved that splitter (drag, keys, Enter/double-click) in this browser
  session: `sessionStorage` `sql-atlas:v1:editor-placed`, so it survives a reload of the tab.
- The growth is never saved to `prefs.panes`: the user's own split is what the next problem
  starts from (growth also resets on Prev/Next).
- **Maximise results**: a chevron button at the right of the results tab bar (`aria-pressed`,
  `data-maximise`) shrinks the editor to its 120 px minimum, eased; pressing it again gives the
  room back. Moving the splitter turns it off.
- **#18:** opening the Custom test tab with a test in it grows the card to 55% (at 1280×800 the
  rows editor shows ~8 lines instead of ~4). "Run uses this test" moved into the results tab
  bar's right side (where the run stat sits on Output; `data-custom-target` moved with it), the
  INSERT-only note is one muted line, and the three buttons stay on one compact row (28 px).

## 2. A compact verdict header (critique #2)

Files: `src/lib/components/Verdict.svelte` (rewritten header), `TestStrip.svelte`,
`SideBySide.svelte`, `+page.svelte`.

- `Verdict` now owns the whole Submit, from the first test: one row with the title (Space
  Grotesk 20 px) and the test strip at its right. While the tests run the title reads "Running
  test 3 of 7…" in muted text; the strip is the same element from first test to verdict, so it
  never jumps or replays its pops. The page passes the "waiting for PostgreSQL" and slow re-run
  states in as a `pending` snippet.
- A failure: the test and the reason on one line ("Test 5 of 7 · Repeat customers · Right number
  of rows, but…", reason in `--fail`), then "What it checks" as one muted line with a "more"
  button when it's cut (`aria-expanded`), and **Run on this test** / **Copy to custom test** as
  26 px ghost buttons at its right. The help sentence is each button's `title`, and stays in the
  DOM as visually hidden text in `[data-try]`.
- The reason's hint ("Too few rows: something drops rows…") moved under the diff.
- "Show only differing rows" moved from its own row above the tables into the "Your output"
  side's header bar (`.shead`), so the tables start right under the verdict header.
- Measured (`measure.mjs`, the count-customers trap on problem 1, results grown to 55%): the
  diff tables start **108 px** below the results tab bar at 1440×900 (one-line reason) and
  **130 px** at 1280×800 and 1024×768, where the grader's reason wraps to two lines (before:
  ~250 px, and the diff was off-screen). **Deviation:** the critique's ≤ 120 px holds only for
  one-line reasons; I kept the reason whole rather than truncating it, since it is the answer to
  "why did I fail?".
- Error verdicts put "Line 1, column 8" where the reason goes, the message box under the
  header; timeout and slow keep their notes; an empty or non-SELECT submission now has a title
  ("Nothing to submit") above its box. All existing `data-*` hooks are unchanged.

## 3. Accepted is celebrated (critique #5)

Files: `Verdict.svelte`, `TestStrip.svelte` (`celebrate`), `src/lib/components/Confetti.svelte`
(new), `src/lib/countup.ts` (new, + `countup.test.ts`), `+page.svelte` (status chip, confetti),
`tokens.css` (`--pass-glow`, `--on-pass`).

- A hero card on `--pass-soft` with a `--pass-glow` radial behind the ring. The 72 px ring draws
  round from the top (500 ms) over a faint track, its tick draws after it (300 ms, spring), and
  one soft ripple goes out as it closes.
- "Accepted" at 28 px springs in (0.9 → 1, 320 ms, `--ease-spring`); the line under it and the
  buttons fade up 100 / 160 ms later. **Next problem →** is clickable from the first frame.
- The test pills flip edge-on (rotateX) to solid `--pass` with `--on-pass` text, 40 ms apart.
- "7 / 7 tests passed · 19 ms" counts up over 400 ms (`countUp` action; screen readers get a
  hidden plain line instead of the ticking numbers).
- The problem bar's status chip swaps ◐ → ✓ Solved with a spring pop, a quarter turn of the
  tick and one ripple, 300 ms in (after the ring has started).
- **First solve only:** 36 confetti pieces (accent, easy, medium, star, accent-2; rectangles,
  dots and strips) thrown up from the ring, then falling across the right column with a paper
  flutter, all done by 1.2 s, then removed. `aria-hidden`, `pointer-events: none`.
  **Deviation:** the confetti covers the whole right column (editor and results), not just the
  results card: the card is ~290 px tall at 1280×800 when Accepted fits, and pieces thrown up
  from the ring were cut off at its top edge within 100 ms. It's clipped to the column.
- Re-submits get the ring, title, pills and counts, not the confetti or the chip pop.
- Gotcha: the flutter uses the `rotate` property, which applies *outside* `transform`, so with
  the flight path in `transform` the flutter swung the whole path round in 3D (pieces jumped
  hundreds of px). The path is now the `translate` property (translate → rotate → scale →
  transform), the spin stays in `transform`.
- Reduced motion: no confetti (not rendered), the ring and tick drawn, pills solid, counts
  written straight away, no springs.

## 4. Depth in the workspace (critique #4)

Files: `+page.svelte`, `src/lib/components/Splitter.svelte`, `tokens.css`.

- The three panes are cards on `--bg`: `--radius`, 1 px `--pane-border`, `--pane-depth`, 8 px
  from the window edges and 8 px apart. Light: a hairline plus a soft drop shadow on a slightly
  darker border (`#d5dde3`, a step past `--border`, which faded into `--bg`). Dark: the inner
  top highlight, a deep shadow, and a border a step lighter than `--border` (`#263139`), so the
  cards read clearly against the near-black page.
- The gutters are the splitters (`Splitter.svelte` restyled): nothing at rest, a grip fades in
  on hover, a drag or keyboard focus draws a 2 px accent line down the gutter with an accent grip
  (still the focus ring the a11y test checks). The hit area grew from 8 px to 14 px (an
  `::after` 3 px over each card's edge). Keyboard behaviour is unchanged.
- Run / Submit were already inside the results pane; now they're its footer: `--surface-2` with
  a `--border-soft` rule above, inside the card's rounded corners.
- The problem and results cards clip to their corners; the editor card doesn't (the settings
  menu can hang below a short editor), so its toolbar and CodeMirror round their own corners.
- Pane maths: the left/right fractions are of the width inside the 8 px padding, so saved sizes
  and the e2e pixel checks still hold.
- Not done (out of scope, critique #3): merging the site header into the problem bar.

## Tests changed or added

- `e2e/workspace.spec.ts`: a failed Submit grows the results to 55% without saving prefs, and
  Maximise toggles (`aria-pressed`, editor at 120 px, back to 55%); a 14-line query keeps the
  editor where it is; after the user moves the splitter, nothing moves it, even after a reload.
- `e2e/submit.spec.ts`: the compact header (diff ≤ 125 px under the tab bar at 1440, strip in
  the title's row, tooltip and hidden help text, "more"/"less"); Accepted's first solve
  (celebrating strip, counts, confetti `aria-hidden` and gone after the moment, status pop) and
  a re-submit without confetti; Accepted under reduced motion (no confetti pieces, counts final).
- `e2e/custom-test.spec.ts`: opening the custom test grows the results, the tab bar says "Run
  uses this test", the buttons share a row.
- `e2e/a11y.spec.ts`: an axe scan with the results maximised and "What it checks" expanded.
- Unit: `countup.test.ts` (new), `tokens.test.ts` (`--on-pass` on `--pass`).

## Checks

- `npm run -s check`: 0 errors, 0 warnings.
- `npm test`: 625 passed (26 files).
- Full Chrome e2e (CI-style build: `build:problems --traps-json`, then
  `BASE_PATH=/sql-atlas build:site`; `E2E_PREBUILT=1 E2E_TRAPS_JSON=…`, against a
  self-restarting preview): **458 passed** on the first run, axe green in both themes.
- `npx tsx tools/e2e-shard.ts plan 8`: still even, 206 s per runner (56–58 tests each). The 8 new
  tests weigh their file's median there; their real time is ~25 s in all (3–4 s each), well under
  20% of a runner, so `e2e/durations.json` was not re-recorded.

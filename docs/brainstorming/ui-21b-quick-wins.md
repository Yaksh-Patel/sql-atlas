# Chunk 21b: UI quick wins 2–10

Built 2026-12-12 from the *Quick wins* list in `ui-critique.md` (number 1, the rounded runtime,
was already done). Desktop only; light and dark; every animation is off under
`prefers-reduced-motion` (CSS through `base.css`'s block, Svelte transitions through `ms()`).
New rules are in `docs/DESIGN.md` (*Site tokens*, *Layout rules*, *Motion*, *Empty states*).

Screenshots (before/after, both themes, 1440×900 and 1024×768) are in
`/private/tmp/claude-501/s/927736525878/scratchpad/21b/`: `before/` and `after/`, named
`<theme>-<width>-<state>.png`; `shoot.mjs` takes them (`run.sh after` starts a fresh preview,
shoots, stops it). The seed is 53/107 solved with "Dates and time" complete, so every state
shows. `after-reduced/` repeats it with reduced motion (dark 1440, light 1024): reveals, rows and rings appear without animating.

## New shared pieces

- **Tokens** (`src/lib/styles/tokens.css`): `--card-depth`, `--lift`, `--lift-shadow`,
  `--hero-glow`, `--dur-feedback` (160 ms), `--dur-entry` (240 ms), `--ease-spring`. Two new
  contrast pairs in `tokens.test.ts`: `--text-muted` and `--accent` on `--bg-alt` (a hovered
  list row).
- `src/lib/tabstrip.ts`: a Svelte action for a tab strip's sliding underline and edge fades.
- `src/lib/ghost.ts` (+ test): the blurred stand-ins' shapes for hints and the Solution gate.
- `src/lib/components/ZeroRows.svelte`: the 404's "query, then (0 rows)" device, reused.
- `filters.ts` `emptyQuery()` (+ test) and `verdict.ts` `runStat()` (+ test).

## Per item

**2. Mini rings on home's Study plans tile.** `src/routes/+page.svelte`. A 16 px ring (one
accent stroke, 2.5 px, on a `--border` track) before each plan name; a finished plan pops a
filled ✓ disc (spring). Rings draw in over 600 ms, 60 ms apart, after progress loads. Names and
`n/total` counts are unchanged text, laid out as before (12g's decluttered tile); the ring is an
addition at the left, `aria-hidden`. Judgment: kept, it doesn't clutter: one colour, one small
shape, and the rows still read as "name … count" (see `*-home.png`). A plan with nothing solved
shows only the faint track, so a first visit stays quiet.

**3. Tab strip.** `src/routes/problems/[slug]/+page.svelte`, `tabstrip.ts`. Gap between labels
24 → 16 px. "Submissions" reads "History" when the left pane is under 480 px (a CSS container
query; the hidden label is `display: none`, so the accessible name follows what is shown). At
1024 px all six tabs now fit (`light-1024-ws-initial.png`); before, "Notes" was cut off. When
the strip does overflow (a pane dragged narrower) a mask fades whichever edge has more. Chose a
480 px threshold, not the critique's 420: the full labels need ~500 px, and the default pane at
1280 px (e2e's viewport) is 537 px, so tests keep the full name there.

**4. Run stat in the results tab bar, rows fade in.** `+page.svelte`, `RunOutput.svelte`,
`ResultTable.svelte`, `verdict.ts`. "4 rows · 3.0 ms" (mono, muted) at the right of the results
tab bar after a Run, fading in on each new result. The Run table loses its row-count footer
(`foot="auto"`: it still shows when rows are cut at 200), and the line under it now says only
which data ran ("Ran on the example's data"). The first 12 rows fade up 16 ms apart, 160 ms
each (`enter`, keyed on the outcome so every Run replays it). Other tables (statement, diff,
side by side) are unchanged.

**5. Problem list rows.** `src/routes/problems/+page.svelte`. At most two categories, with the
filtered ones moved first so a hit is never hidden, then a "+n" chip. Its tooltip (all
categories) shows on row hover and when the row has keyboard focus; screen readers get the rest
as hidden text (the old `title` attribute is gone). Hover or focus grows a 2 px accent bar at
the row's left and turns the title accent (160 ms). Solved titles are `--text-muted`.
Each category name still truncates on its own when even two don't fit (1024 px).

**6. Dark-theme card depth.** `tokens.css`, home, plan tiles, plan page, problems summary and
table, progress cards, the activity calendar, schema cards. `--card-depth`: in dark a 1 px
inner top highlight (white 5%), in light a hairline 1 px shadow. Home's Continue tile gets a
radial accent glow behind it (`--hero-glow`, accent at 13% in dark / 10% in light: at the
critique's 6% it measured +3 on the green channel, invisible). The workspace panes are not
cards yet (that's critique item 4, M effort), so they're untouched.

**7. Hints and Solution gate.** `+page.svelte`, `ghost.ts`. An unrevealed hint is a dashed card
of blurred lines as long as the hint (line count and last-line length from its length only);
the next one has the "Show hint n" button centred on it and an accent dashed border, later
ones a small lock + "Hint n" label. The Solution gate shows the reference solution's *shape*
blurred (line indents, word lengths, keywords in the keyword colour) under a centred card with
the existing copy and button. Neither puts any of the hidden text in the DOM (tested). On
reveal, only what was just revealed sharpens out of a blur (240 ms); revisiting the tab doesn't
replay it. Hint text still goes through `hintParts` (inline code, SQL colours); focus still
moves to the revealed text / the solution heading. Gotcha: a blurred layer forms its own
stacking layer and painted over the button (and swallowed its click), so the button, label and
gate card are lifted with `position: relative; z-index: 1`.

**8. Empty states.** `ZeroRows.svelte`, `+error.svelte`, problems page, workspace, `Ring.svelte`,
home. The 404 now uses `ZeroRows` (same look, SQL coloured by the editor's highlighter). The
empty problem list shows its filters as the query that found nothing
(`SELECT id, title FROM problems WHERE difficulty = 'hard' AND title ILIKE '%zzz%';`, then
"(0 rows)" a beat later) above the existing "No problems match." text and button. A problem's
empty Submissions tab does the same (`… FROM submissions WHERE problem = 1;`). Home's progress
tile on a first visit (after mount, nothing solved) draws its ring as dashes that march into
place once, with "Solve one to start the ring" under the count. Skipped: the Output pane's
"Run your query…" placeholder and the progress page's empty sections, which already explain
themselves in a sentence; three uses of the joke felt like enough.

**9. Plans index tiles.** `PlanCard.svelte`, `plans/+page.svelte`. Each tile: title, the plan's
blurb (clamped to three lines), the per-difficulty rows (no Total row, no rule), the segmented
bar, then a footer: "Continue: step 7 →" (or "Start: step 1 →"; a link straight into the
problem with `?plan=`) and "13 / 26 solved" at the right; a finished plan says "✓ Plan
complete". The tile was one big link; now the title link is stretched over the tile so the
footer can be a separate link without nesting links (the tile still opens the plan page when
clicked anywhere else, and draws one focus ring round the tile). Skipped from item 12 (the M
half): the 44 px ring. The tiles still have uneven gaps when a neighbour has a two-line title
and three rows ("SQL basics" vs "Window functions"); smaller than before because the blurb
fills most of it.

**10. Hover lift and sliding tab underline (14 b, c).** Home tiles, topic cards and plan tiles
already rose 2 px on hover; now they share the tokens (`--lift`, `--lift-shadow`, 160 ms), the
dark shadow keeps the inner highlight, and a press settles the card back (60 ms). Both workspace
tab strips (left: Description…Notes; results: Output / Test results / Custom test) draw one
underline that slides to the selected tab (180 ms) via `tabstrip.ts`; before hydration each
tab draws its own. The new panel fades in over 120 ms (a fade-in, not a cross-fade: two panels
at once would jump the layout).

## Tests changed or added

- `e2e/editor.spec.ts`: the Run line reads "Ran on the example's data"; the tab bar shows
  "n rows · t ms"; the Run table has no footer.
- `e2e/pages.spec.ts`: hints and the gate show blurred stand-ins without the hidden text; the
  empty Submissions tab shows the `(0 rows)` query; home's first visit shows the dashed ring and
  its line, gone once something is solved.
- `e2e/problem-list.spec.ts`: the empty list shows its filters as SQL; new test for two
  categories + "+n" (hidden text, tooltip on hover, a filtered category moves first) and muted
  solved titles.
- `e2e/plans.spec.ts`: tiles show the blurb, no Total, "Start: step 1"; after progress
  "Continue: step 3" links into the problem; a finished plan says "Plan complete" and home shows
  its ✓ disc.
- `e2e/workspace.spec.ts`: new test for the tab strip (underline follows the selected tab,
  "History" at 1024 px, the right-edge fade).
- Unit: `ghost.test.ts` (new), `filters.test.ts` (`emptyQuery`), `verdict.test.ts` (`runStat`),
  `tokens.test.ts` (two new contrast pairs).

## Checks

- `npm run -s check`: 0 errors, 0 warnings.
- `npm test`: 620 passed (25 files).
- Full Chrome e2e (`E2E_PREBUILT=1`, CI-style build): **450 passed**, axe green in both
  themes. One earlier run lost its preview server to the sandbox's passing EPERM; reran against
  a self-restarting preview. Another caught two of my own new locators matching two `.zero`
  elements; fixed with a `data-zero-rows` hook.

## Sandbox notes for the next run

- `vite preview` keeps serving the old asset hashes after a rebuild (pages came out unstyled):
  restart it after every `build:site`.
- `build:seo` can fail with `ENOTEMPTY` on `static/og`; rerunning works.

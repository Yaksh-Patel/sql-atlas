# UI critique (chunk 21a)

Written 2026-12-11 from 168 screenshots of the **live site**, light and dark, at 1440×900 and
1280×800 (plus 1024×768 in light), with seeded progress (38/107 solved, 48 active days).
Screenshots are in `/private/tmp/claude-501/s/334940117761/scratchpad/shots/` (prefix `ws-` =
workspace states, `pg-` = pages, `first-` = first visit; then theme, width, name). The script is
`shoot.mjs` in the same folder. Read-only pass: nothing here is built yet.

## Overall impression

The site is clean, consistent and legible in both themes: tokens are applied carefully, the
difficulty colours read at a glance, the diff view and "explain this error" box are better than
what the sites it resembles offer, and dark mode is not an afterthought. What it lacks is
**hierarchy and depth**: every surface is a flat white (or flat near-black) card with a 1 px
border, every page is a stack of same-weight boxes, and the one place people spend 95 % of
their time, the workspace, gives its best content (the verdict and the diff) the smallest box
on screen. **The single biggest problem: after Submit, the answer to "why did I fail?" is below
the fold.** At 1280×800 the results pane shows the test strip, the verdict line and one clipped
banner; both diff tables need scrolling inside a ~250 px window while an editor with five lines
of SQL keeps ~340 px of empty grey above it.

## Ranked issues

Effort: S = under an hour or two, M = half a day, L = a day or more. "A11y risk" is the risk to
contrast, axe and keyboard behaviour.

1. **Workspace · results pane is too small at the moment it matters.** After a failed Submit the
   pane shows ~250 px (1280×800) or ~290 px (1440×900): strip, "Wrong answer", two meta lines,
   the action row, and the reason banner cut in half; the diff is entirely off-screen
   (`ws-light-1280-04-submit-fail`, `ws-light-1440-04-submit-fail`). **Change:** when a verdict
   or a Run result arrives and the results pane is under 55 % of the right column, animate the
   horizontal splitter to 45 / 55 (editor / results), 260 ms, the site easing; never shrink the
   editor below the lines it holds + 2, never move it if the user dragged the splitter in this
   session, and add a "maximise results" chevron on the results tab bar (toggle, `aria-pressed`).
   Effort M. A11y risk low (announce nothing new; respect reduced motion = jump).

2. **Workspace · verdict header wastes its height.** Five stacked rows sit above the diff: pill
   strip, "Wrong answer", "Test 1 of 6 (the example) · Sample", "What it checks", a button row
   with a sentence of help text, then the reason. **Change:** one compact header: verdict title
   (Space Grotesk 20 px) with the reason on the same line as its subtitle, the strip right-aligned
   in that row, "What it checks" as a single muted line, and **Copy to custom test** / **Run on
   this test** as small ghost buttons at the right with the help sentence moved to a `title` /
   tooltip. Target: diff tables start ≤ 120 px below the tab bar (now ~250 px). Effort M. A11y
   risk low (keep the text in the DOM for screen readers).

3. **Workspace · three bars of chrome before any content (158 px).** Site header 62 px + problem
   bar 50 px + tab/toolbar row 42 px; at 800 px tall that is 20 % of the screen
   (`ws-light-1280-01-initial`). **Change:** on the workspace only, merge the site header into
   the problem bar: logo mark (no wordmark) at the left as the home link, then `‹ Problems`,
   number, title, star, difficulty, status; Prev/Next, plan chip and theme toggle at the right;
   the four nav links go behind the logo's menu or stay reachable from `‹ Problems`. One 52 px
   bar saves 60 px for editor and results. Effort M. A11y risk medium (the nav landmark and Tab
   order change: update `e2e/a11y.spec.ts`'s Tab walk).

4. **Workspace · no depth: panes are flat regions split by hairlines.** The question pane is
   white, the editor is flat `--code-bg`, results are white again; the only separators are 1 px
   borders and a splitter you have to hunt for (`ws-light-1440-01-initial`; in dark the three
   regions are nearly the same colour, `ws-dark-1440-04-submit-fail`). **Change:** put the
   workspace on `--bg` and make the three panes rounded cards (10 px radius, 1 px `--border`,
   `--shadow`) with 8 px gutters; the gutters are the splitters (grip appears on hover, turns
   accent on drag/focus as now). The Run / Submit bar becomes the results card's footer instead
   of a full-width strip. Effort M. A11y risk low (splitter hit area grows; keep its focus ring).

5. **Accepted is under-celebrated.** The moment the whole product builds towards is a pale
   green box with a 50 px ring and a handful of 3 px dots (`ws-light-1440-06a-submit-pass-early`,
   `-06-submit-pass`); it is the same size as an info banner. **Change:** a fuller moment, still
   inside the results card: ring 72 px drawing over 500 ms, title "Accepted" at 28 px with a
   spring scale-in (0.9 → 1, 320 ms, `cubic-bezier(.34,1.56,.64,1)`), 24–30 confetti pieces in
   accent / easy / medium / star colours falling ~600 px over 1.2 s, the six test pills flipping
   to green in a 40 ms stagger, counts ("6 / 6 tests", "13 ms") counting up over 400 ms, and the
   problem bar's status chip swapping ◐ → ✓ with a pop. First solve of a problem only gets the
   confetti; re-submits get the ring. Effort M. A11y risk low (all off under reduced motion, as
   now; confetti is `aria-hidden`).

6. **Data pages sit in the prose column.** Home, Problems and the Plans index use 1124 px; plan
   detail, Progress, About and 404 all use the 720 px reading column. On a 1440 screen Progress
   and a plan page leave 360 px empty on each side while showing a 53-week calendar at ~9 px
   cells and a 26-row bar list (`pg-light-1440-progress-full`, `pg-light-1440-plan-basics`), and
   moving between Problems and Progress makes the left edge jump 200 px. **Change:** `--wide`
   (1180) for every app page; the 720 px column only for About and 404 text. Progress and plan
   detail move to `--wide` with a two-column layout (see 7 and 9). Effort M. A11y risk none.

7. **Progress page is a long single column (2,800 px) with its best parts small.** Rings card,
   then the calendar, then 26 topic bars at one per row, then submissions, backup, reset.
   **Change:** at `--wide`: row 1 = rings card (left, 5/12) + Activity card (right, 7/12, cells
   ~10 px with 3 px gaps so the year fills the card); row 2 = "By topic" as a two-column grid of
   13 rows each (label, bar, count) + "Recent submissions" beside or below; backup tools and
   Start over collapse into one "Your data" section at the bottom. Page drops to roughly one and
   a half screens. Effort M. A11y risk low (calendar keyboard grid unchanged; check focus order).

8. **Problem list · the table starts at y = 387 px.** Kicker + 44 px h1 + summary card, search
   row, filter row, count row: nine and a half problems are visible at 1440×900 and eight at
   1280×800 (`pg-light-1440-problems`). **Change:** drop the "PRACTICE" kicker, put the h1
   (32 px) and the solved summary on one line, merge the difficulty chips into the filter row
   (search · Easy/Medium/Hard · Category · Domain · Status · Sort · Random on one line at
   ≥ 1280, wrapping to two at 1024), and move "107 problems" into the table header's left cell.
   Table starts at ~230 px; rows go from 50 px to 44 px. Gains 4–5 rows. Effort M. A11y risk low.

9. **Plan detail · the step list is undifferentiated and partly redundant.** In SQL basics every
   row carries an identical "Easy" pill; status sits in a column 60 px short of the right edge
   with an empty gutter after it; solved and unsolved rows look the same weight; the "next up"
   row is a faint tint (`pg-dark-1440-plan-basics-full`). **Change:** a vertical step rail: a
   2 px line down the left with a 20 px node per step (filled green ✓, amber ◐, hollow, and the
   next step as an accent ring with a soft pulse once); solved titles drop to `--text-muted`;
   hide the difficulty pill when the whole plan is one difficulty; right-align status; section
   headings get "5 / 5" counts. Rows stagger in (24 ms apart, 300 ms rise). Effort M. A11y risk
   low (nodes are decorative; status text stays).

10. **Home · the three tiles have the same weight and the page ends in dead space.** "Continue"
    is the one action that matters but it is the same size as two read-only tiles, with 60 px of
    empty space inside it; the topic grid truncates seven labels ("Aggregation & GRO…",
    "Anti-joins & NOT EXI…", "Conditional logic (CA…") and leaves a lone "JSON" tile on a sixth
    row (`pg-light-1440-home-full`, `first-light-1440-home`). **Change:** Continue tile spans
    5/12 with a larger title (26 px), category pills and the hidden-test count filling the gap;
    progress 4/12; plans 3/12. Topics become a 4-column grid at ≥ 1280 (26 topics = 6.5 rows →
    use 13 × 2 compact rows or let the last row centre) with labels wrapping to two lines instead
    of truncating. Effort M. A11y risk none.

11. **Home · Study plans tile is a bare text table.** Stacked bars were rejected; plain
    `16/26` numbers went too far the other way: no sense of how far along each plan is
    (`pg-light-1440-home`). **Change:** a 16 px mini ring (single accent stroke, 2.5 px) before
    each plan name, filled to solved/total, with the count kept at the right; a completed plan
    shows a filled ✓ disc. One colour, one shape, so it reads at a glance and is not the stacked
    bar. Rings draw in over 600 ms, 60 ms stagger. Effort S. A11y risk none (`aria-hidden`; the
    numbers carry the meaning).

12. **Plans index · tiles are number tables with a hole in the middle.** "SQL basics" and "The
    Hard set" have ~90 px of empty space between title and their single row, because all tiles
    share a height and the table is bottom-aligned; nothing says what a plan is for
    (`pg-light-1440-plans`). **Change:** each tile: title, the one-line blurb (it exists; it is
    only on the detail page), a 44 px ring with `16/26` at the left of a per-difficulty count
    line ("Easy 16/26" in colour), and "Continue: step 7 →" as the footer link. Drop the Total
    row and the rule. Effort S–M. A11y risk none.

13. **Type scale is ad hoc and the display face is under-used.** Page h1s are 44 px (Problems,
    Plans), ~26 px (home), 40 px (About); section heads are ~19 px; body in the statement is
    15.5 px; tiles mix 20 and 22 px. Space Grotesk appears only on h1/h2 and big numbers.
    **Change:** one scale in `tokens.css` (12 / 13 / 14 / 16 / 20 / 26 / 34 / 44) and use it
    everywhere: page h1 34 px (44 px only on About), section h2 20 px, tile titles 20 px, body
    16 px on reading pages, 15 px in the workspace; verdict titles and tab labels of the
    workspace move to Space Grotesk 500. Effort M. A11y risk none.

14. **Motion is nearly all 0.18 s colour fades.** In the CSS there is one 28 ms row stagger, ring
    and bar fills (0.6–0.9 s), the accepted draw/burst and a 0.22 s pop; tabs, tiles, dropdowns,
    hints, panels and page changes just appear. **Change:** (a) page enter: content blocks rise
    8 px + fade, 320 ms, 40 ms stagger, max 6 blocks; (b) tab switches: the underline slides
    between tabs (180 ms) and the panel cross-fades 120 ms; (c) tiles and rows lift 2 px with a
    shadow on hover (160 ms); (d) hint reveal: height + fade 240 ms; (e) numbers on home /
    progress count up 600 ms (already done for rings: extend to every count); (f) filter chips
    pop in 160 ms with a spring. Nothing over 400 ms on anything the user is waiting for. Effort
    M. A11y risk low (all behind the existing reduced-motion block).

15. **Workspace · Run result is fine but static, and its footer is clipped.** The "4 rows" footer
    of the result table sits half under the Run/Submit bar at 1440×900 and the fourth row is cut
    at 1280×800 (`ws-light-1440-02-run-ok`, `ws-dark-1280-02-run-ok`). **Change:** fixed by 1 and
    4; also put row count and timing ("4 rows · 12 ms") in the results tab bar's right side
    rather than a table footer, and fade rows in (first 12 rows, 16 ms stagger, 160 ms).
    Effort S. A11y risk none.

16. **Bug · unrounded runtime in Submissions.** A row reads `6/6 tests  13.200000286102295 ms`
    (`ws-light-1440-07-tab-submissions`); the verdict panel rounds the same number to "13 ms".
    **Change:** `Math.round(s.ms)` at `src/routes/problems/[slug]/+page.svelte` (the `sub-ms`
    span). Effort S. A11y risk none.

17. **Workspace · tab strip overflows with no cue.** At 1024 wide the sixth tab ("Notes") is cut
    off entirely with no fade or arrow (`ws-light-1024-01-initial`). **Change:** shorten labels
    under 420 px pane width ("Submissions" → "History"), tighten the tab gap from 24 to 16 px,
    and add the right-edge fade the result tables already use. Effort S. A11y risk none.

18. **Workspace · Custom test tab crams an editor into ~170 px.** With the default split the
    custom-rows editor shows seven lines under two rows of controls (`ws-light-1440-08-custom-
    created`). **Change:** fixed mostly by 1 (opening the tab grows the results card to 60 %);
    also put the "Run uses this test" note in the tab bar's right side and keep the three buttons
    on one compact row. Effort S after 1. A11y risk none.

19. **Hints and Solution gate feel like forms.** Hints are tinted boxes with a button in a dashed
    box; revealed and unrevealed states are similar in weight (`ws-light-1440-07-tab-hints`).
    **Change:** unrevealed hints as blurred placeholder lines with a centred "Reveal hint 3"
    button; reveal un-blurs over 240 ms. Same treatment for the Solution gate. Effort S. A11y
    risk low (blur is decorative: the real text must not be in the DOM until revealed).

20. **Problem list · rows are plain and the categories column truncates.** Three category names
    rarely fit ("Window functio…", "NU…"); there is no hover state visible beyond a tint; the
    solved tick is the only status signal (`pg-light-1440-problems`). **Change:** show at most
    two categories plus "+1" (full list in a tooltip and on focus); on hover the row gets a 2 px
    accent bar at the left and the title turns accent (140 ms); solved rows' titles drop to
    `--text-muted` so the eye lands on what is left to do. Effort S. A11y risk low (muted title
    still passes 4.5:1 on surface and on hovered `--bg-alt`: tokens test covers it).

21. **Dark theme · cards barely separate from the page.** `--surface` #12181c on `--bg` #0a0e10
    with a #242e35 border: tiles, the workspace regions and the metadata box in the statement
    nearly merge (`pg-dark-1440-home`, `ws-dark-1440-10-description-scrolled`). **Change:** keep
    the shared tokens; add depth instead: a 1 px inner top highlight
    (`inset 0 1px 0 rgba(255,255,255,.04)`) on cards and a faint radial accent glow
    (accent at 6 %) behind the primary tile / verdict card. Effort S. A11y risk none (text
    colours untouched).

22. **Footer and empty states are plain.** The 404 is the best page on the site for personality
    (the `SELECT … (0 rows)` joke); "No problems match" and the first-visit progress tile (a grey
    "0 %") have none (`pg-light-1440-problems-empty`, `first-light-1440-home`). **Change:** reuse
    the 404's device: the empty list shows the query that found nothing
    (`… WHERE title ILIKE '%zzzzqqq%'  (0 rows)`); the first-visit progress tile says "Solve one
    to start the ring" with the ring drawn as a dashed track. Effort S. A11y risk none.

## Direction: what "very good" looks like here

**Layout.** Two page widths with a clear rule: 1180 px for anything with data, 720 px for prose only. App
pages use a 12-column grid with 20 px gutters and pair things side by side (rings beside the
calendar, a plan's summary beside its steps) instead of stacking cards down a narrow column.
Page headers get short: the h1 and the page's one summary number share a line, and content
starts within 200 px of the top.

**Type.** One scale (12 / 13 / 14 / 16 / 20 / 26 / 34 / 44) with fixed roles. Space Grotesk does
more work: every heading, every big number, verdict titles, tile titles, workspace tabs. IBM
Plex Sans stays for body and controls; JetBrains Mono stays for code, tables, ids and small-caps
kickers, but kickers are used sparingly (the tile label on home, section labels in the
statement), not above every h1.

**Spacing.** A 4 px base with named steps (4 / 8 / 12 / 16 / 24 / 32 / 48). Cards pad 20–24 px;
table rows are 44 px on list pages and 32 px in result tables; sections are 48 px apart. The
workspace is denser than the rest of the site on purpose: 8 px gutters, 12–16 px padding.

**Colour.** The shared tokens stay as they are. What changes is how surfaces are layered: page
on `--bg`, cards on `--surface` with a real shadow in light and an inner highlight in dark, and
one accent-tinted "hero" surface per screen (Continue on home, the summary on a plan, the
verdict card in the workspace) so the eye has a landing place. Difficulty and verdict colours
stay the only saturated hues besides the accent; the star stays gold.

**Motion.** Three tiers, all on the shared easing (`cubic-bezier(.22,.61,.36,1)`) plus one
spring (`cubic-bezier(.34,1.56,.64,1)`) for arrivals. *Feedback* (hover, press, tab underline):
120–180 ms. *Entry* (page blocks, rows, hints, dropdowns): 240–320 ms with 24–40 ms staggers,
capped at about half a second in total. *Celebration* (Accepted, a plan completed, a streak
day): up to 1.2 s, once, never blocking a click. Numbers always count up; rings and bars always
draw. Pane drags and typing never animate. Everything is off under reduced motion.

**The workspace.** One 52 px bar (logo, back, number, title, star, difficulty, status; plan
chip, Prev / Next, theme) and then three cards on `--bg` with 8 px gutters that double as
splitters. The left card holds the statement with a sticky tab row; the right column holds the
editor card and the results card. The editor is as tall as it needs to be, not as tall as it can
be: the results card owns the leftover height and grows to 55–60 % whenever a result, a verdict
or the custom test arrives, unless the user has placed the splitter. Run / Submit live in the
results card's footer with the engine chip beside them, so the action and its outcome are in one
place. A verdict is one compact header (title, reason, test strip, two small actions) and then
the diff straight away; Accepted takes the whole card for a second and then settles into "Next
problem →" as the primary button. Row count and timing sit in the results tab bar.

## Quick wins (S effort, high value)

1. Round the runtime in the Submissions list (item 16; a visible bug).
2. Mini rings on home's Study plans tile (item 11).
3. Tab strip: tighter gap, shorter labels when narrow, right-edge fade (item 17).
4. Row count and timing in the results tab bar; result rows fade in (item 15).
5. Problem list rows: two categories + "+n", hover accent bar, muted solved titles (item 20).
6. Dark-theme card depth: inner highlight plus a faint accent glow on the hero tile (item 21).
7. Hints and Solution gate: blurred placeholders with a reveal animation (item 19).
8. Empty states with the 404's `(0 rows)` voice; dashed first-visit ring (item 22).
9. Plans index tiles: add the blurb and a "Continue: step n →" footer, drop the Total row
   (item 12, the S half).
10. Hover lift on tiles and plan cards, sliding tab underline (item 14 b and c only).

## Not captured

- Motion itself: screenshots are stills, so item 14 comes from reading the CSS (durations and
  keyframes in `src/`), plus one early frame of the Accepted burst.
- Row hover on the problem list (the hover step timed out) and the check-as-you-type lint
  tooltip, Vim mode line, find/replace panel, "too slow" and timeout verdicts, and the transfer
  link import prompt.
- The custom-test flow was captured in light at 1440 only (in the other runs a custom test was
  already seeded, so the "create" state did not appear; the existing-test state did).
- 1024 px was captured in light only, as planned.

# Product spec

What the site does and how it behaves. Engine and storage details are in `ARCHITECTURE.md`.

## Audience and promise

People preparing for data analyst, data scientist and analytics engineer interviews, and anyone
who wants to get better at SQL. The promise: **open the site, pick a problem, write SQL, know
whether it's right, with no sign-up.** Progress stays on your device. Signing in to carry it
across devices is optional and comes later.

What sets it apart from the sites it resembles:
- **Free and no login wall.** Every problem, hint and solution is open.
- **Strict, honest grading.** Every problem ships with edge-case datasets (NULLs, ties, empty
  groups, duplicates, boundary dates) and known-wrong answers that are checked to fail.
- **Real PostgreSQL**, the dialect most interview platforms use.
- **Explains why an answer failed**: which test, what it was checking, your output next to the
  expected output.

## Pages (v1)

| Route | Page |
|---|---|
| `/` | Home: one-line title, three tiles (continue/start, progress, study plans), topics |
| `/problems` | Problem list with filters |
| `/problems/<slug>` | Problem workspace (statement + editor + results) |
| `/plans` | Study plans: one tile per plan (chunk 12e; tiles redesigned in 12g) |
| `/plans/<slug>` | One study plan: intro, progress ring, Continue, ordered steps under section headings |
| `/progress` | Your progress: solved by difficulty, activity calendar and streaks, by category, export/import, reset |
| `/about` | What this is, how grading works, credits, feedback link (GitHub issues) |
| `404` | Themed not-found page |

*Home (chunk 9, decluttered in chunk 12g):* no hero copy. A small one-line `h1` ("Practise
PostgreSQL in your browser") with **Browse problems** on the right; the meta description keeps
the longer pitch. Then one row of three equal tiles:
- **Continue / Start**: **Pick up where you left off** (the unsolved problem worked on most
  recently: number, title, difficulty, "Last tried …", Continue) or, with nothing in progress,
  **Start with** / **Up next** (the easiest unsolved problem, its hidden-test count, Start
  solving); **All done** once everything is solved.
- **Your progress** (links to `/progress`): a ring with the overall solved percentage in its
  centre, rounded **down** (99.6 % reads 99 %, never 100 % with a problem open), `34 / 80 solved`
  beside it (plus "n attempted"), and one bar per difficulty with counts only.
- **Study plans** (links to `/plans`): "Study plans" as the tile's title (display face, the
  Continue tile's title size), "5 plans" under it, then one row per plan in index order: its
  name and `solved/total`. No bars (Yaksh, 2026-12-10: the stacked bars didn't read) and no blurbs.

Below, **Practise by topic**: compact chips (label, `solved/total`, thin bar), one per category
that has problems, linking to the filtered list. No copy on home runs past one line; "No
sign-up, progress stays in this browser" and how grading works live in About. The prerendered
page shows the first-visit view; progress fills in after mount. Rules in `src/lib/stats.ts`.

## Problem list (`/problems`)

```
┌──────────────────────────────────────────────────────────────────────────────┐
│ [logo] SQL Atlas            Problems  Study plans  Progress  About  [◐]     │
├──────────────────────────────────────────────────────────────────────────────┤
│ Problems                     [ 35 / 107 solved ▓▓░░  Easy 12/36 · Med … ]   │
│ [⌕ Title, number or concept /] (Easy)(Medium)(Hard) [Category▾] [Domain▾]   │
│                                [Status▾] [Sort: Default (#)▾] [Random]      │
│ (Medium ×) (Joins ×)                                          Clear all     │  ← only while filtered
├──────────────────────────────────────────────────────────────────────────────┤
│ 9 OF 107   Title                        Difficulty  Categories      Domain  │
│ ✓  0027   Depot on-time rate …          Medium      Joins · CTEs +1  Logist.│
│    0029   Last-click attribution        Medium      Joins · Window… +1 Mark.│
└──────────────────────────────────────────────────────────────────────────────┘
  ✓ solved   ◐ attempted   ☐ not started   ★ bookmarked   🗎 note
```

One heading line (h1 + solved summary), one toolbar line at ≥ 1280 (the filter group wraps to a
second line at 1024), the shown count in the table header's left cell, 44 px rows (chunk 21c).

**Filters** (all combine with AND across filters, OR within one filter):

| Filter | Type | Values |
|---|---|---|
| Difficulty | multi-select chips | Easy, Medium, Hard |
| Category (concept) | multi-select dropdown with search and counts | taxonomy in `CONTENT.md` |
| Domain | multi-select dropdown | E-commerce, Product analytics, Finance, HR, Streaming, Logistics, … |
| Status | multi-select | Not started, Attempted, Solved; then Bookmarked and Has a note, which narrow the others (AND) |
| Search | text | title, slug, number, category names |
| Sort | single | Default (#), Difficulty, Title, Recently attempted |

- Category filter has a **Match any / Match all** toggle (any = OR, all = problem must have every
  picked category). Default: any.
- Each option shows how many problems it would leave (`Joins (14)`). For OR filters (difficulty,
  domain, status, categories in *any* mode) an option's count ignores that filter's own picks, so
  picking Easy doesn't zero Medium. In *all* mode a category's count is the problems that have the
  picked categories and this one. Logic: `src/lib/filters.ts`.
- The table also shows each problem's **domain** (a column after Categories).
- Filter state lives in the **URL query** (`?difficulty=medium,hard&cat=joins`), so a filtered
  view can be bookmarked and shared. Last-used filters are also remembered locally: opening a
  bare `/problems/` restores them. Unknown values in a link are ignored. Press `/` to search.
- "Random" opens a random problem from the current filtered set, preferring unsolved ones.
- Empty state: "No problems match", with a "Clear filters" button.
- No mobile layout (desktop only for now; see *Supported devices* below).

## Problem workspace (`/problems/<slug>`)

Two panes like LeetCode / DataLemur, with a draggable divider. The right pane splits again into
editor (top) and results (bottom), also draggable. Divider positions are remembered.

```
┌──────────────────────────────────────────────────────────────────────────────┐
│ ← Problems   0004 · Second-highest order value   Medium   [< Prev] [Next >]  │
├───────────────────────────────────┬──────────────────────────────────────────┤
│ [Description][Tables][Hints][Solution][Submissions]  │ PostgreSQL  [Reset] [⤢]      │
│                                   │  1 SELECT customer_id,                  │
│ Statement (markdown)              │  2        MAX(amount) …                 │
│                                   │  3                                      │
│ Tables used: orders, customers    │                                         │
│                                   ├─────────────────── ═══ ─────────────────┤
│ Example input (sample tables)     │ [Output][Test results]                  │
│ Expected output (sample)          │  customer_id │ second_highest          │
│                                   │  101         │ 250.00                  │
│ Categories · Domain · Added date  │  3 rows · 12 ms                         │
│                                   │            [ Run  ⌘↵ ]   [ Submit  ⌘⇧↵ ]│
└───────────────────────────────────┴──────────────────────────────────────────┘
```

**Left pane tabs**
- **Description**: statement, the tables it uses (columns, types, keys), the sample input
  rendered as tables, the sample expected output, and notes ("order by X", "round to 2 dp").
  Category and domain pills link back to the filtered list.
- **Tables**: every table's schema with the full sample data, scrollable.
- **Hints**: 1–3 hints, each revealed one at a time.
- **Solution**: reference solution and explanation, plus alternatives where useful. Hidden behind
  a "Show solution" confirm until the problem is solved; after that it opens directly.
- **Submissions**: this device's past submissions (time, verdict, tests passed, runtime); click
  one to load its code into the editor.
- *As built (chunk 9):* five tabs (the strip scrolls sideways when the pane is narrow).
  **Hints** are numbered cards, one "Show hint n" button at a time; they close again on another
  problem. **Solution** shows "Try it yourself first?" with a Show solution button until the
  problem is solved (then it opens directly): the reference SQL (coloured like the editor) with
  Copy to editor, the explanation (its ```` ```sql ```` blocks coloured at build time) and "Other
  correct answers" from `alt/*.sql`, each with its leading comment as a note. **Submissions**
  (count badge on the tab) lists the last 20 newest first as expandable rows (verdict, `k/N
  tests`, ms, "3 min ago"); opening one shows its code and Load into editor. Loading code says so
  in a strip under the pane and is one undo (`⌘Z`) away from what was there.
- **Notes** (chunk 12i): a private plain-text note per problem (monospace textarea, not
  markdown), saved 400 ms after typing stops and on blur / leaving, a quiet "Saved", a counter
  from 4,500 characters, capped at 5,000. A dot on the tab when the problem has a note.
- **Bookmark** (chunk 12i): a star button right after the title in the top bar (`aria-pressed`;
  Shift+Alt+S from anywhere on the page, the editor included, listed in the shortcut sheet).
  The problem list shows a star and a note mark after the title, and `/progress` has an
  "n bookmarked" link to `/problems/?status=bookmarked`.

**Right pane**
- Editor: SQL highlighting, autocomplete of table and column names for this problem (also after
  an alias once the `FROM` names it; never keywords after a dot), bracket matching, comment
  toggle (`⌘/`), format button (later), font size setting (A− / A+, 11–22 px, remembered).
  Postgres errors mark the line they point at until the next edit.
- *Explain this error (chunk 12h):* under Postgres's message, in Run's error box, a Submit that ends
  in an error and the check-as-you-type hover, two short lines: **What it means** and **Try**,
  with names from the message and the problem's tables filled in ("did you mean `order_date`?").
  A static catalogue (`src/lib/errors/explain.ts`); an error it doesn't know shows Postgres's
  message alone.
- *Editor as built (chunk 9b, VS Code habits):* find / replace in the editor (`⌘F`, `⌘⌥F`
  focuses Replace; panel at the top, themed; go to line `⌘⌥G`); `⌘D` next occurrence, `⌘⇧L` all
  occurrences, other occurrences of a selected word highlighted; multiple cursors (Alt+click or
  ⌘/Ctrl+click, `⌘⌥↑/↓`, Escape back to one); box selection with **Shift+Alt+drag** (VS Code's
  binding; plain Alt+drag stays free for Alt+click); drag-and-drop text. **Format** (toolbar icon,
  `⇧⌥F`): `sql-formatter`, PostgreSQL, upper-case keywords and functions, 4-space indent, one undo
  step; unparseable SQL leaves the text alone and says where it stopped. **Run selection**: with
  text selected the button reads "Run selection" and runs only that; the output says "Ran the
  selection (lines a–b)" and skips the example check; an error's line is the editor's line.
  Submit always grades the whole editor. **Hover** a table (its columns), a column (type, table,
  keys; narrowed after `table.`) or a built-in function (signature + one line).
  **Function completions** (~70 functions in `src/lib/editor/functions.ts`) show the signature
  and fill numbered placeholders to Tab through (`DATE_TRUNC('month', source)`, window functions
  add `OVER ()`). **Click to insert**: table and column names in the schema cards insert at the
  cursor. **Wrap** toggle (icon, `⌥Z`, remembered as `prefs.editorWrap`). **`?`** opens the
  shortcuts sheet (`src/lib/editor/shortcuts.ts`, ⌘ or Ctrl per platform). Tab, auto-indent and
  the formatter all indent by 4 spaces (CodeMirror's default of 2 was changed in chunk 12f).
- *Editor settings (chunk 12f):* a gear in the editor toolbar opens four switches, each
  remembered in prefs and applied to both the query editor and the custom-test editor (the check
  is on the query editor only). **Check as you type** (`editorCheck`, on): 750 ms after typing
  stops, the engine parses and analyses the query against test 0's tables without running it
  and underlines Postgres's first complaint (syntax, unknown table, column or function), message
  on hover; a query that parses but isn't a SELECT gets Run's "Only SELECT queries" on its first
  keyword. Skipped whenever the engine is busy, so it never delays Run. **Coloured brackets**
  (`editorBrackets`, on): matched pairs cycle through three colours by depth; brackets in
  strings and comments don't count. **Indentation guides** (`editorGuides`, on): a faint line
  per 4-space level, the cursor's block darker. **Vim key bindings** (`editorVim`, off;
  `@replit/codemirror-vim`, fetched only when first switched on): block cursor and a mode line
  under the editor; Run, Submit, Format and Wrap keys still win; Escape then Tab still leaves the
  editor.
- Drafts autosave per problem as you type (debounced). Reset restores the starter code after a
  confirm (built as a two-step button: "Click again to reset", which lapses after 4 s).
- The Run and Submit buttons carry their shortcut inside the button as a key cap (`Run ⌘↵`,
  `Submit ⌘⇧↵`; Ctrl on Windows/Linux). Yaksh asked for this on 2026-12-05 in place of the hint
  line beside the buttons.
- **Run** (`⌘/Ctrl+Enter`): runs on the sample dataset only. Shows your output as a table (first
  200 rows, with a row count and timing) and, beneath it, whether it matches the sample expected
  output. Errors show the Postgres message and line.
- **Submit** (`⌘/Ctrl+Shift+Enter`): runs on every test dataset, sample and hidden.
  - **Accepted**: a brief celebration (respects reduced motion), tests passed `8/8`, runtime, a
    "Next problem" button. Marks the problem solved.
  - **Wrong answer**: the first failing test's name and what it checks (e.g. "Ties for the
    second-highest value"), that dataset's input tables, your output next to the expected output
    with differing rows highlighted, and the reason (`wrong row count: 3 vs 4`,
    `column count 2 vs 3`, `row order differs, and this problem asks for ORDER BY …`).
  - **Error / Timeout**: message, which test, and a hint for timeouts (likely a Cartesian join).
  - **Correct, but too slow** (chunk 12d): a test went past 3 s, but run again with up to 20 s
    its output was right (and every other test passed). Lists each slow test and its time, with
    a hint (quadratic subqueries and self-joins). Not solved; the submission shows *Too slow*.
    While the second run is going, the tests panel says so and offers **Stop**.
  - *As built (chunk 7):* Submit switches the results pane to **Test results**: a strip of one
    pill per test ticks in (✓ passed, ✗ failed, – skipped after the first failure, `k/N`), then
    the verdict. Wrong answer shows test `k of N`, its name, "What it checks", the grader's
    reason, a hint for row-count / order / column problems, your output and the expected output
    side by side (stacked when the pane is narrower than 620 px) with numbered rows, marks
    (`+` yours but not expected, `−` expected but missing, `~` out of order; the first wrong cell
    underlined) and a "Show only differing rows" switch, then that test's input tables (read
    back from the engine). Errors on a hidden test show its input too. Accepted shows a drawn
    check with a small burst (none under reduced motion), `All N tests passed · X ms`, and
    Next problem / All problems. Run switches back to **Output**.
- **Custom test** (chunk 12b, 2026-12-06; Yaksh asked for LeetCode-style own test cases): a
  third results tab. With none yet, it explains and offers **+ Create a custom test**, which
  copies the example's rows as `INSERT` text (tables the example leaves empty get a commented
  template) and points Run at it. The tab then shows a second editor for the rows (table and
  column completion), **Reset to example** and **Delete** (two-step, like Reset), and **Run on
  this test**; Mod-Enter in either editor runs. Run on it shows your output beside the
  **reference solution's** output on the same rows, with the usual diff marks, under a banner
  ("Run uses your custom test · … · Edit it · Back to the example"). If the reference errors or
  times out on the rows, that is said plainly and only your output shows. Rows that aren't
  plain `INSERT … VALUES` into the problem's tables, or that Postgres rejects (a bad date, a
  missing foreign key), show the error in the Custom test tab with the line marked. A dot on
  the tab shows a test exists (filled while Run uses it). It never checks anything hidden,
  never affects Submit or the solved status (a Run still counts as an attempt, like any Run),
  and is saved per problem with the rest of the progress (export, import, reset).
- **After a failed Submit** (any failing test, the example included) the verdict has an action
  row: **Run on this test** (hidden tests only; Run already uses the example) and **Copy to
  custom test**, which puts that test's rows into the custom test (two clicks if it would
  replace one), points Run at it and opens its tab. Copies of the large generated tests (up to
  ~310 KB) fit: the custom test limit is 512 KB.
- Engine status chip: "Loading PostgreSQL…" while the WASM loads (it starts loading as soon as
  the page opens), then ready.
- Focus mode (`⤢`): hide the left pane.

## Supported devices: desktop only for now (Yaksh, 2026-12-05)

- Supported: desktop Chrome, Edge, Firefox and Safari, window **at least 1024 px wide**.
- Below 1024 px, or on a phone or tablet: a friendly full-page notice, "SQL Atlas is built for
  desktop browsers. Open this link on a computer", with a copy-link button. The home and About
  pages may stay readable; the workspace is not offered. No mobile layouts are built.
- Why: the editor-beside-question layout needs width, and the engine uses ~400 MB per tab
  (`docs/spikes/engine.md`), untested on phones. Mobile support is in the backlog.

## Study plans (`/plans`, chunk 12e)

Curated, ordered paths through the problems (the idea of LeetCode's study plans, not their
content). Plans live in `problems/_plans.yaml` (slug, title, blurb, sections of problem slugs);
the build rejects unknown slugs and repeats within a plan, and a problem may sit in several
plans. Plan progress is the problems' progress: no storage of its own.

- `/plans/`: the `h1` and a grid of tiles, three a row at desktop widths (chunk 12g: no kicker or
  lede; the pitch is the meta description). A tile (`PlanCard.svelte`) is the title with →, then a
  small table: one row per difficulty the plan has (label in its difficulty colour, `solved / total`
  right-aligned in tabular figures), a rule, a **Total** row, and the shared segmented
  `DifficultyBar`. No blurb on the tile; it stays on the plan's own page.
- `/plans/<slug>/`: back link, title and blurb, a summary card (a ring of `k/N` solved, then
  *Start the plan* or *Next up: step N, <title>* with **Continue**, or *Plan complete* when every
  step is solved), then the steps numbered through the whole plan, under section headings, with
  difficulty and ✓ / ◐ status; the next step is highlighted. Continue goes to the **first
  unsolved step in plan order** (an attempted step later on doesn't jump the queue).
  *Since chunk 21d* the page uses the wide column: intro and steps at the left, the summary card
  at the right (sticky while the steps scroll). The steps hang on a rail of nodes (✓ solved,
  ◐ attempted, hollow, and an accent ring on the next step); solved titles are muted; the
  difficulty pill only shows when the plan mixes difficulties; each section heading shows how
  many of its steps are solved.

  ```
  ‹ All study plans
  STUDY PLAN                                          ┌─────────────────────────┐
  Window functions, start to finish                   │ (10/27)  Easy     1 / 5 │
  From your first RANK to gaps and islands…           │  Solved  Medium  7 / 17 │
                                                      │          Hard     2 / 5 │
  Ranking                                    3 / 5    │          ▬▬▬▬─────────  │
  ┌─────────────────────────────────────────────┐     │ Next up: step 3, Top-…  │
  │ ●  1  0054 Rank players…    Easy    ✓ Solved │     │ [Continue]              │
  │ ●  2  0030 Season leader…   Medium  ✓ Solved │     └─────────────────────────┘
  │ ◎  3  0002 Top-two revenue… Medium           │  ← next step: accent ring, tinted row
  │ ◐  4  0024 Each employee's… Medium ◐ Attempted│
  │ ○  5  0097 Where each…      Easy             │
  └─────────────────────────────────────────────┘
  ```
- Steps link to `/problems/<slug>/?plan=<plan>`. A problem opened that way shows a chip in its
  bar, *Step 4 of 14 in SQL basics* (links to the plan), and Prev / Next move within the plan;
  on the last step Next reads **Plan** and goes back to it. After an accepted Submit the button
  reads *Next in plan →* (or *Back to <plan> →*). Without `?plan`, or with a plan that doesn't
  include the problem, nav is by problem number as before.
- Home has one **Study plans** tile (each plan's name and solved/total; see *Home* above); the header nav has **Study plans** between Problems and Progress.
- First plans (Yaksh, 2026-12-10): SQL basics (14 Easy) · Window functions, start to finish (16) ·
  Dates and time (12) · Interview warm-up (15) · The Hard set (all 19 Hard). New batches get
  folded into the plans that fit.

## Progress (`/progress`)

- Totals and a ring per difficulty, solved per category (bar list), recent activity.
- **Export progress** (downloads a JSON file) and **Import** (merges; solved always wins).
- **Copy transfer link**: progress compressed into a URL; open it on another device to import.
- Reset all progress (typed confirm).
- *As built (chunk 8):* the storage note, solved/attempted totals and three cards: Export
  progress, Import a file (the report says what was added, updated or already up to date) and
  Copy transfer link (also shown in a box to copy by hand). Opening a transfer link shows "Import
  from a transfer link?" with what it carries, Import / Not now. The workspace bar shows
  ✓ Solved or ◐ Attempted after the difficulty.
- *As built (chunk 9):* a card of rings (all problems, then one per difficulty in its colour)
  over the totals line; **By topic** bars (solved green, attempted amber, with a legend; each
  label links to the filtered list); **Recent submissions** (last 10 across problems); the
  back-up tools; then **Start over**: type `reset` to enable Reset all progress. Reset keeps an
  export-format copy under `sql-atlas:v1:progress:backup:<time>` (not shown in the UI), and
  prefs (theme, panes, font size) survive it.
- *As built (chunk 12j):* an **Activity** card under the rings: 53 Monday-first weeks ending
  with this week (future days blank), month labels on the first week starting in a new month,
  Mon / Wed / Fri labels, cells shaded by that day's **submissions** (0, 1, 2–3, 4–6, 7+; Runs
  don't shade). **Current streak** and **Longest streak** top right; an active day has at least
  one Submit, and today still counts until midnight if yesterday was active. Hover a cell, or
  focus the grid and use the arrows / Home / End: "3 submissions, 1 solved, 4 runs · Thu 4 Dec"
  (year added outside the current one). Screen readers get one labelled block ("Active on 23
  days in the last year; current streak 3 days, longest 9.") and each day announced politely
  while moving. Footer: "Active on n days in the last year" and a Less → More scale. The home
  page shows nothing new.
- *As built (2026-12-30):* **Recent submissions** starts at 10 rows; **Show more** adds 20 at a
  time and the list scrolls inside its card. Clicking a calendar day (or Enter on it) narrows the
  list to that day, with clock times and a **Show all days** button; the same day again also goes
  back. If the day counted more submissions than are kept (20 per problem), the card says so.
- A note in plain words: "Progress is saved in this browser only. Clearing site data, private
  windows, or (on Safari) not visiting for 7 days can erase it. Export to keep a copy."
- *As built (chunk 21d):* the page moved from the reading column to the wide one and into two
  columns (about 1.9k px tall at 1440×900 with a year of activity and 10 submissions, was 3.2k).
  No kicker. The h1 and the storage note, then a 5 / 12 + 7 / 12 grid: the rings card beside
  the Activity card (the year fills the card's width), then Recent submissions (title on one
  line, verdict · tests · when under it) beside **By topic** in two columns (filled top to
  bottom). The back-up tools and Start over are one **Your data** section at the bottom. Tab
  goes rings' links → calendar grid → recent → topics → Your data.

  ```
  Your progress
  Progress is saved in this browser only. …

  ┌ rings (5/12) ─────────────────┐ ┌ Activity (7/12) ──────── streaks ┐
  │ (29/109) (5/36) (15/42) (9/31)│ │ Dec Jan … ▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪ │
  │ 29 solved · 4 attempted · …   │ │ Active on 127 days   Less ▪▪▪ More│
  └───────────────────────────────┘ └───────────────────────────────────┘
  ┌ Recent submissions ───────────┐ ┌ By topic ────── ■ solved ■ attempted ┐
  │ 0003 Longest daily activity…  │ │ Filtering & sorting 3/6 │ Conditional… 1/8 │
  │ [Accepted] 7/7 tests   2 min  │ │ ▬▬▬▬▬▬─────            │ ▬────────     │
  │ …ten rows                     │ │ …13 rows a column                       │
  └───────────────────────────────┘ └───────────────────────────────────────┘
  Your data
  [Export progress] …   [Import a file] …   [Copy transfer link] …
  ┃ Start over  Erases every…            Type reset to confirm [____] [Reset all progress]
  ```

## Phase 2 (planned, not built in v1)

- Optional sign-in (GitHub, Google, email link) to sync progress across devices; local progress
  merges into the account on first sign-in. The site keeps working fully without it.
- Custom domain.
- Later ideas, unordered: bookmarks and personal notes, a
  playground with the domain datasets, DML problems (graded on table state), streak calendar, per-problem discussion via GitHub Discussions.

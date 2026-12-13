# Gemini sandbox vs our workspace: what to borrow

Written 2026-12-13. Read-only pass: nothing here is built.

**What was compared.** The Gemini page is one HTML file (Tailwind, sql.js, a `<textarea>` editor,
three problems). It was rendered locally in Chrome. Ours is the **live site**, four problems:
`review-scores-wide-to-long` (1 table, 7 columns), `delivered-revenue-by-payment-method`
(1 table), `mandatory-training-still-to-do` (3 tables), `every-map-in-rotation` (4 tables).
Both at 1440×900 and 1280×800. Schema statistics come from the 109 compiled problems in
`static/data/problems/`.

Screenshots: `/private/tmp/claude-501/s/927736525878/scratchpad/critique/` (`ours-<theme>-<width>-t<tables>-<state>.png`,
`gemini-<width>-<state>.png`). The script is
`/private/tmp/claude-501/s/927736525878/scratchpad/critique-scripts/shoot.mjs`. The scratchpad is
temporary.

The Gemini page carries a real company's name and "asked at"-style framing. None of that, and
none of its three problems, belongs in this repo (CLAUDE.md non-negotiables 2 and 3). This note
is about layout only.

## 1. How each one presents the schema

| | Gemini sandbox | SQL Atlas (Description tab) |
|---|---|---|
| Structure | One box, "Database Tables & Sample Rows". Table pills in its header pick **one** table. | Two sections: **Tables** (one `SchemaCard` per table), then **Example input** (one grid per table). The **Tables** tab repeats both, uncapped, plus the DDL. |
| Columns + types | A wrapping row of chips, `name TYPE`, above the rows. | A vertical list, one column per 27 px line: name, type, keys. Types also sit in each grid header's tooltip. |
| Types shown | SQLite's: `INTEGER`, `TEXT`, `REAL`. Dates are `TEXT`. | Postgres's: `date`, `timestamp`, `numeric`, `boolean`. More worth showing than Gemini's. |
| Keys, relationships | None. | `PK` chip and `→ table.column` chip. 30 FK columns over 26 problems. |
| Sample rows | Directly under the chips. Capped at 208 px, up to 25 rows, no row count. | In a separate section, 260–600 px further down. Capped at 300 px each, with a row count footer. |
| Interaction | Pills switch table. | Click a table or column name to insert it at the cursor. Hover in the editor shows columns. Autocomplete knows the schema. |
| Sits after | Statement (short) and a "Required output" box. | Tags, statement (with its column/meaning table), the grading rules box. |
| Expected output | Never shown until a failed Submit. | Its own section, last. |

Measured (left pane, light theme):

| | Pane (w × h) | Scroll height | Schema starts at | Schema + rows take |
|---|---|---|---|---|
| Gemini, 1440 | 600 × 839 | 911–984 px | 471–544 px | 308–312 px (one table) |
| Gemini, 1280 | 533 × 739 | 956–1083 px | 516–615 px | 312–341 px (one table) |
| Ours, 1440 | 596 × 727 | 1654–3000 px | 663–842 px | 666 px (1 table) to 1896 px (4 tables) |
| Ours, 1280 | 529 × 627 | 1736–3078 px | 745–943 px | 666 px (1 table) to 1897 px (4 tables) |

What that means:

- **Gemini:** the whole left pane is about 1.3 screens. At 1440 the box and its first table are
  on screen at load (`gemini-1440-p1.png`).
- **Ours:** the Description is 2.3 to 4.9 pane heights. On all four problems the Tables heading
  is below the fold at load, at both sizes (`ours-light-1280-t3-desc.png`). On the 4-table
  problem, Expected output starts 2816 px down at 1280.
- **Our column names appear twice.** Once in the schema card, again as the grid header a few
  hundred px later. On the 3-table problem at 1280 the Tables section is 536 px and Example
  input is 941 px (`ours-light-1440-t3-desc-tables.png`).
- **Gemini pays for its compactness.** Only one table is visible at a time. Its own problem 1
  needs `users.account_status` and `orders.buyer_id` together; you flip pills to trace one buyer.
  It also has no keys, and its statements are a third the length of ours.

So the thing to learn is not the chips. It is: **one object per table (name, columns with
types, rows together), and a bounded height.** Ours splits the object in two and lets it run long.

## 2. Ideas worth borrowing

### A. One card per table: columns and rows together (top pick)

Merge "Tables" and "Example input" into a single section. Each table is one card: head, a
compact column strip, then the sample rows.

```
TABLES AND EXAMPLE ROWS                                  (h2: mono caps, --accent, as now)

┌──────────────────────────────────────────────────────┐  card: --radius-sm, 1px --border,
│ employees                                     7 rows │  --card-depth. Head: --bg-alt,
├──────────────────────────────────────────────────────┤  name --syn-function 600, mono 0.8rem,
│ employee_id  integer  PK    hired_on  date           │  count --text-muted 0.7rem
│ full_name    text           left_on   date           │
├──────────────────────────────────────────────────────┤  strip: the current <ul>, in two CSS
│ employee_id │ full_name         │ hired_on   │ left… │  columns when the pane is ≥ 480 px
│           1 │ Maya Okonkwo      │ 2019-04-01 │ NULL  │  (container query `left-pane`, already
│           2 │ Tomasz Wierzbicki │ 2021-09-13 │ NULL  │  used by the tab strip). Type in
│           … 6 rows shown                             │  --syn-keyword. PK / FK chips as now.
│ Show all 7 rows                                      │
└──────────────────────────────────────────────────────┘  rows: ResultTable, flush (no border or
                                                          radius of its own), --border-soft rule
```

- **What the user gains.** Types sit right above the values they describe. No column list read
  twice. A shorter page: about 150 px saved on a 1-table problem, 300–400 px on a 3-table one
  (estimate: three 4/3/5-column tables go from 1477 px to about 1090 px at 1280). Expected
  output moves up by the same amount.
- **Why a two-column list and not Gemini's chips.** Same height as chips at our pane width (a
  chip like `completion_id integer PK` is ~170 px, so three per row at best). An aligned list
  scans faster than a ragged chip row. It keeps click-to-insert, PK and FK as they are. An FK line
  spans both columns (`employee_id integer → employees.employee_id` needs ~320 px).
- **Row cap, optional but it's where most of the height is.** Median sample table has 13 rows,
  so most grids hit today's 300 px cap. In the Description, show 6 rows then "Show all 13 rows"
  (expands in place). The Tables tab stays uncapped. That gives the Tables tab a clear job: the
  full reference view. Today it is close to a copy of the Description's lower half.
- **Files.** `src/lib/components/SchemaCard.svelte` (a `children` snippet for the rows, the
  two-column strip, row count in the head always); `ResultTable.svelte` (a `flush` prop; the
  6-row preview if taken); `src/routes/problems/[slug]/+page.svelte` (both panels, CSS);
  `e2e/workspace.spec.ts` and any spec that finds the "Example input" heading; `docs/PRODUCT.md`,
  `docs/DESIGN.md`.
- **Size.** M.
- **Risks.**
  - At 1024 px the pane is under 480 px, so the strip falls back to one column. No gain there
    except the merged card. No loss either.
  - Custom test and the verdict copy say "the example". Keep that word in the heading or lead
    line so they still point at something.
  - Prerendering: none. All of it is static data already in the page.
  - A long `numeric(10,2)` or `timestamptz` type in a half-width cell: check the 7-column
    tables (5 exist) at 1280 before settling the column gap.
  - axe: the card is a group, not a new landmark. Keep the grid's `role="region"` label.

### B. A "Tables" jump row at the top of the Description

PRODUCT.md's first mockup had a "Tables used: orders, customers" line. It was never built. Put
it under the tag row:

```
(Anti-joins & NOT EXISTS) (Subqueries) (Joins) (NULL handling) (HR)
Tables  employees · courses · training_completions        ↓ Expected output
        mono 0.8rem, names in --syn-function, labels --text-muted; each is a button
```

Each name scrolls its card to the top of the pane (smooth, instant under reduced motion). Its
`title` lists the columns. "Expected output" jumps to that heading.

- **What the user gains.** The schema's shape is on screen at load, which is what the Gemini
  page gets from being short. One click instead of a 700–2800 px scroll.
- **Files.** `+page.svelte` only. One e2e test.
- **Size.** S.
- **Risks.** One more line above the statement (~28 px). Four long table names wrap to two
  lines at 1024. Don't make the names insert into the editor here: that's the cards' job, and
  two meanings for one click would confuse.

### C. Bring the differing cell into view in the diff

Gemini's failure at 1280 shows the weakness plainly: the message says column
`days_since_first_order` is wrong, and that column is off-screen in both tables
(`gemini-1280-fail.png`). Ours marks the cell (`markCell`) and fades the cut edge, but nothing
in `SideBySide.svelte` or `ResultTable.svelte` scrolls to it. From code only; not reproduced on
the live site, because a wide enough failing result takes a crafted query.

- **Change.** When a diff mounts with a marked cell (or first marked row) outside the
  scroller, scroll both sides to it. No animation needed.
- **Files.** `ResultTable.svelte`, a test in `e2e/submit.spec.ts`.
- **Size.** S. **Risk.** Low. Don't steal focus; scroll position only.

### D. Smaller things

- **Row count in the card head in both tabs** ("7 rows"). Today only the Tables tab has it.
  Comes free with A.
- **Types under column names in the grid header.** Considered, not recommended. By a
  character-width estimate about half of our sample tables (81 of 167) are wider than the pane
  at 1280, so a header-only type line hides columns behind a horizontal scroll. The strip in A
  shows them all. Keep the header tooltip.

## 3. Other things the comparison brings out

Where Gemini does something better:

- **Bounded left pane.** Covered above. It is the main lesson.
- **Output spec as its own box.** "Required output columns & ordering" is easy to find again.
  Ours has the same content (the column/meaning table, the rules box) and it is better written,
  but the rules box sits between the statement and the tables, so it is another ~100 px before
  the schema. Not worth moving on its own; B makes it moot.
- **A failure sentence that names row and column.** "Value mismatch at Row 1, Column X:
  expected 12, got 0." Ours gives a reason plus a marked diff, which is more. No change.

Where Gemini is worse, and ours should stay as it is:

- **One dataset, no hidden tests.** Its "all edge cases" is one seed. A hard-coded answer passes.
- **Starter code is most of the answer** with a `TODO`. Ours starts empty. Right for practice.
- **Solution has no gate**, and "Copy into Editor" then Submit marks it verified.
- **Editor.** A textarea: no highlighting, no autocomplete, no hover. Tab is trapped (a keyboard
  user can't leave the editor). Only Run has a shortcut.
- **Diff.** Stops at the first mismatch, order-sensitive only, no row marks, no "only differing
  rows", no edge fades.
- **Results table.** Numbers left-aligned and trailing zeros dropped (`25`, `45.5`, `150` in a
  money column). Ours shows Postgres text, right-aligned.
- **Run on zero rows** says "0 rows" in a box and drops the column headers.
- **Colour.** Indigo, emerald, amber and rose all carry meaning at once; emoji in headings;
  shouting caps ("ALL EDGE CASES PASSED"). Ours is calmer and the pass moment is far better.
- **Engine badge** ("SQLite Ready") is the same idea as our `EngineChip`. Already there.

## 4. Keep as is

- **All tables visible together.** Don't adopt the table switcher. 50 of 109 problems use two
  or more tables, and reading a join needs both in view. The switcher is how Gemini gets short;
  A and the row cap get most of that without hiding anything.
- **The vertical, aligned column list** (now in two columns). Don't switch to chips.
- **PK and FK chips, click-to-insert, editor hover, schema autocomplete.** Gemini has none.
  They also mean the schema doesn't need to be pinned on screen while typing, so no sticky
  schema panel.
- **Section order:** statement, tables, expected output. It's the convention users know.
- **The Tables tab.** It is the uncapped reference plus the DDL. Removing it would free tab-strip
  room at 1024, but 21b already made six tabs fit, and tests and PRODUCT.md name it. Churn.
- **Empty editor, gated hints and solution, hidden tests.** See section 3.
- **Result tables, the verdict header, Accepted, the diff, Run/Submit footer, shortcuts,
  empty-state copy in the Output tab.** All ahead of the Gemini page. 21b and 21c just settled
  them.
- **Light theme as an equal.** Gemini is dark only.
- **The type tooltip on grid headers.** Cheap and correct; stays alongside A.

## 5. Recommendation

Do, in this order:

1. **A. One card per table** (M). Merge Tables and Example input; two-column column strip;
   row count in the head. Take the 6-row preview with "Show all" in the same pass.
2. **B. Tables jump row under the tags** (S). Puts the schema's shape on screen at load.
3. **C. Scroll the diff to the differing cell** (S). Confirm the gap on a wide result first.

Skip:

- The table switcher (hides half of a join).
- Chips instead of the aligned list.
- Types in the grid header.
- A sticky or always-visible schema panel.
- Anything from Gemini's run/submit flow, editor, colours or starter code.

Honest size of the win: A and the row cap shorten a 3-table Description by roughly a quarter.
They do not get the schema above the fold; our statements are 450–730 px and should stay
first. B is what answers "show me the tables at the top".

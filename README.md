# SQL Atlas

A free SQL practice site: pick a problem, write PostgreSQL in the browser, and get graded against
strict hidden test cases. No sign-up; your progress stays in your browser.

**Live at [yaksh-patel.github.io/sql-atlas](https://yaksh-patel.github.io/sql-atlas/)**: 40
problems (14 Easy, 16 Medium, 10 Hard) across 25 SQL topics and 10 fictional business datasets.
Built for desktop browsers (Chrome, Edge, Firefox, Safari) in a window at least 1024 px wide.

## How it works

- A problem list with multi-select filters for difficulty, topic, domain and status, plus search.
- A workspace with the question on the left, and a SQL editor and results on the right. The
  editor knows the problem's tables, completes names, explains functions on hover, and formats.
- **Run** checks your query on the sample data. **Submit** checks it on every hidden test dataset.
  A **custom test** lets you write your own rows and see your output beside the reference
  solution's on them.
- Every problem has hints, a reference solution with notes on other correct approaches, and an
  explanation of the mistakes people usually make.
- Everything runs in your browser on a real PostgreSQL engine
  ([PGlite](https://github.com/electric-sql/pglite), Postgres compiled to WebAssembly). There is
  no server. Progress, drafts, custom tests and your last submissions are kept in `localStorage`, with export,
  import and a transfer link to move them to another browser.

## How grading works

Each problem has 6–10 test datasets, each built to catch a specific mistake: NULLs in
join keys or measures, ties at a ranking boundary, empty groups, duplicate rows, fan-out joins,
date boundaries (month end, leap day, midnight), and a few thousand generated rows for problems
where the wrong grain or an accidental cross join only shows at scale.

Your result must match the expected one on every test:

- **Rows** compare as a multiset unless the question asks for an order.
- **Numbers** compare by value (`2` equals `2.0`); float columns use a small tolerance.
- **Text, dates, timestamps and booleans** compare as exact Postgres text, in a UTC session, so
  case, whitespace and the output type count (a `date` is not a timestamp at midnight).
- **NULL** matches only NULL.
- Each test has a 3-second limit. A runaway query is stopped by restarting the engine's worker.

The expected outputs are computed at build time with the same PGlite engine that runs your
query in the browser, so the two can never disagree on dialect.

### Why you can trust the tests

`npm run build:problems` refuses to publish a problem unless it passes ten quality gates
([`docs/CONTENT.md`](docs/CONTENT.md) §4). The important ones:

- The reference solution and every alternative correct solution pass every test.
- **Every known wrong answer fails at least one test.** Each problem keeps 5–7 of them in
  `traps/` (`COUNT(*)` vs `COUNT(col)`, `INNER` where `LEFT` is needed, `RANK` vs
  `DENSE_RANK`, `NOT IN` with a NULL…). If a trap slips through, the build fails.
- The reference gives the same answer with every table's rows stored in reverse order, so
  "top N" questions can't depend on row order.
- Every correct solution runs each test in under 1 second, well inside the browser's limit.

The end-to-end tests then submit every reference, alternative and trap in a real browser and
check that each trap fails at the same test the build says it should.

## Contributing a problem

Found a mistake? [Open an issue](https://github.com/Yaksh-Patel/sql-atlas/issues/new/choose).
New problems are welcome as pull requests. Each problem is a folder of plain files:

```
problems/0041-your-problem-slug/
  problem.md        front matter (id, slug, title, difficulty, categories, domain, hints) + the question
  schema.sql        CREATE TABLE statements, no data
  tests/01-sample.sql, 02-….sql   one dataset per test, starting with "-- name:" and "-- checks:" lines
  solution.sql      the reference answer
  alt/*.sql         other correct approaches (optional, each starts with a "-- " note)
  traps/*.sql       wrong answers the tests must catch (aim for 3–6)
  explanation.md    Approach / Common mistakes / In an interview
```

[`docs/CONTENT.md`](docs/CONTENT.md) has the rules: originality (no problems copied or
paraphrased from other sites, no real company names), how to write the statement, the test-case
checklist, and the gates. Write the problem, then run
`npm run build:problems -- --check --matrix` until it passes and every trap is caught by a
hidden test, not only the sample. `problems/_taxonomy.yaml` lists the topics and
`problems/_domains/` the house style of each fictional company.

## Docs

| File | What |
|---|---|
| [`STATUS.md`](STATUS.md) | Where the build is; read first |
| [`docs/PLAN.md`](docs/PLAN.md) | Chunked build plan |
| [`docs/PRODUCT.md`](docs/PRODUCT.md) | Pages, layout, filters, behaviour |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Engine, grading, storage, deploy, sign-in later |
| [`docs/CONTENT.md`](docs/CONTENT.md) | How problems and test cases are written |
| [`docs/DESIGN.md`](docs/DESIGN.md) | Theme and layout |
| [`docs/brainstorming/`](docs/brainstorming/) | Names, decisions log |

## Continue on a new machine

1. Install **Node 22 LTS or newer** (the old machine had Node 26) and git. Set your personal git
   identity for this repo if the new machine also has a work identity.
2. `git clone git@github.com:Yaksh-Patel/sql-atlas.git && cd sql-atlas`
3. `npm ci`, then `npm test` (unit tests) and `npm run build:problems` (compile and check the
   problems). Then `npm run dev`.
4. In Claude Code, open the folder and say: *"Read STATUS.md and start the current chunk."*
   `CLAUDE.md` loads automatically and explains the rest.
5. For the theme, the source repos are `Yaksh-Patel/Yaksh-Patel.github.io` and
   `Yaksh-Patel/ml-guide` (see `docs/DESIGN.md`).

## Commands

| Command | What |
|---|---|
| `npm run build:problems` | Validate every problem, run the quality gates, write `static/data/` |
| `npm run build:problems -- --check --matrix` | Same, without writing; shows which tests catch each trap |
| `npm test` | Unit tests: grader, engine rules, build pipeline, theme contrast, prefs, filters |
| `npm run test:e2e` | Playwright against the production build at `/sql-atlas/`; needs Google Chrome installed (no browser download) |
| `npm run test:e2e:browsers` | The same suite in Playwright's Firefox and WebKit (after `npx playwright install firefox webkit`); local only |
| `npm run check` | Type check (`src/`, `tools/`, generated tests) |
| `npm run dev` | Site at `http://localhost:5173/` (run `build:problems` once first) |
| `npm run build` | `build:problems`, then the static site in `build/` |
| `BASE_PATH=/sql-atlas npm run build && BASE_PATH=/sql-atlas npm run preview` | The site as GitHub Pages serves it, at `/sql-atlas/` |

## Licence

- **Code** (the site, build tools, configuration): [MIT](LICENSE).
- **Problem content** (everything in `problems/`: statements, datasets, solutions, hints,
  explanations): [CC BY 4.0](LICENSE-CONTENT). Reuse it freely, with credit.

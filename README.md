# SQL Atlas

A free SQL practice site: pick a problem, write PostgreSQL in the browser, and get graded against
strict hidden test cases. No sign-up; your progress stays in your browser.

> **Status:** in development. The problem format, build pipeline and grader exist; the site
> doesn't yet. See [`STATUS.md`](STATUS.md) and [`docs/PLAN.md`](docs/PLAN.md).

## How it will work

- A problem list with multi-select filters for difficulty, category, domain and status.
- A workspace with the question on the left, and a SQL editor and results on the right.
- **Run** checks your query on the sample data. **Submit** checks it on every test dataset,
  including edge cases such as NULLs, ties, empty groups, duplicates and date boundaries.
- Everything runs in your browser on a real PostgreSQL engine
  ([PGlite](https://github.com/electric-sql/pglite), Postgres compiled to WebAssembly). There is
  no server.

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
   problems). `npm run dev` once the site exists (chunk 3).
4. In Claude Code, open the folder and say: *"Read STATUS.md and start the current chunk."*
   `CLAUDE.md` loads automatically and explains the rest.
5. For the theme, the source repos are `Yaksh-Patel/Yaksh-Patel.github.io` and
   `Yaksh-Patel/ml-guide` (see `docs/DESIGN.md`).

## Commands

| Command | What |
|---|---|
| `npm run build:problems` | Validate every problem, run the quality gates, write `static/data/` |
| `npm run build:problems -- --check --matrix` | Same, without writing; shows which tests catch each trap |
| `npm test` | Unit tests: grader, engine rules, build pipeline (pilots and broken fixtures) |
| `npm run check` | Type check (`src/`, `tools/`, generated tests) |

## Licence

- **Code** (the site, build tools, configuration): [MIT](LICENSE).
- **Problem content** (everything in `problems/`: statements, datasets, solutions, hints,
  explanations): [CC BY 4.0](LICENSE-CONTENT). Reuse it freely, with credit.

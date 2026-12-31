<p align="center"><img src="src/lib/assets/favicon.svg" width="64" alt=""></p>

<h1 align="center">SQL Atlas</h1>

<p align="center">Free SQL practice. Pick a problem, write PostgreSQL in the browser, and get graded against strict hidden test cases. No sign-up.</p>

<p align="center">
  <a href="https://yaksh-patel.github.io/sql-atlas/">Open the site</a> ·
  <a href="#how-grading-works">How grading works</a> ·
  <a href="#contributing-a-problem">Contribute a problem</a>
</p>

<p align="center">
  <a href="https://github.com/Yaksh-Patel/sql-atlas/actions/workflows/deploy.yml"><img src="https://github.com/Yaksh-Patel/sql-atlas/actions/workflows/deploy.yml/badge.svg?branch=main" alt="Build and deploy status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/code-MIT-00786a" alt="Code licence: MIT"></a>
</p>

<p align="center">
  <picture>
    <source media="(min-width: 601px) and (prefers-color-scheme: dark)" srcset="docs/img/workspace-dark.png">
    <source media="(min-width: 601px) and (prefers-color-scheme: light)" srcset="docs/img/workspace-light.png">
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/workspace-phone-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/img/workspace-phone-light.png">
    <img src="docs/img/workspace-light.png" width="720" alt="A Medium problem open in SQL Atlas. A query that uses RANK() passes the sample, then fails test 2 of 10, Tie for first place: expected 3 rows, got 2.">
  </picture>
</p>

<p align="center"><sub>This query passes the sample. The second test has a tie for first place, and catches it.</sub></p>

SQL Atlas is a free SQL practice site: pick a problem, write PostgreSQL in the browser, and get graded against
strict hidden test cases. Your progress stays in your browser.

**Live at [yaksh-patel.github.io/sql-atlas](https://yaksh-patel.github.io/sql-atlas/)**: <!--gen:total-->122<!--/gen-->
problems (<!--gen:split-->38 Easy, 52 Medium, 32 Hard<!--/gen-->) across <!--gen:topics-->26<!--/gen--> SQL topics and <!--gen:domains-->10<!--/gen--> fictional business datasets.
Built for desktop browsers (Chrome, Edge, Firefox, Safari) in a window at least 1024 px wide.

## The problems

<!--gen:problems-chart-->

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/problems-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/img/problems-light.svg">
    <img src="docs/img/problems-light.svg" width="640" alt="Chart with one square per problem. 122 problems: 38 Easy, 52 Medium, 32 Hard.">
  </picture>
</p>

<!--/gen-->

<details>
<summary>All topics and datasets, with the number of problems in each</summary>

<!--gen:topic-list-->

**Topics** (a problem can have up to four): Dates & times (46) · Aggregation & GROUP BY (45) · Window functions (37) · Joins (30) · NULL handling (28) · CTEs (22) · Ranking & top-N (17) · LAG / LEAD (12) · Self-joins (11) · Running totals & moving averages (10) · HAVING (9) · Pivoting & conditional aggregation (9) · Conditional logic (CASE) (8) · String functions (8) · Deduplication (8) · Gaps & islands (8) · Recursive CTEs (7) · Data cleaning (7) · Filtering & sorting (6) · Anti-joins & NOT EXISTS (6) · Cohorts & retention (6) · Funnels & conversion (6) · Medians & percentiles (6) · Subqueries (5) · UNION / INTERSECT / EXCEPT (5) · JSON (4)

**Datasets:** E-commerce (14) · Finance (13) · Marketing (13) · HR (12) · Logistics (12) · Healthcare (12) · Gaming (12) · Social (12) · Product analytics (11) · Streaming (11)

<!--/gen-->

</details>

<p align="center">
  <picture>
    <source media="(min-width: 601px) and (prefers-color-scheme: dark)" srcset="docs/img/list-dark.png">
    <source media="(min-width: 601px) and (prefers-color-scheme: light)" srcset="docs/img/list-light.png">
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/list-phone-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/img/list-phone-light.png">
    <img src="docs/img/list-light.png" width="720" alt="The problem list, filtered to Medium problems about window functions. Each row shows a problem's number, title and difficulty; the full page adds categories and domain.">
  </picture>
</p>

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

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/tables-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/img/tables-light.png">
    <img src="docs/img/tables-light.png" width="400" alt="The Tables tab of the same problem: the columns and types of the products table, and its ten sample rows.">
  </picture>
</p>

## How grading works

Each problem has <!--gen:tests-->6–12<!--/gen--> test datasets, each built to catch a specific mistake: NULLs in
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

This is one problem: <!--gen:trap-problem-->Top-two revenue products in each category, with 10 tests and 7 known wrong answers. 3 of them are caught by one test only. The chart doesn't name them, because that would give the answer away<!--/gen-->.

<!--gen:traps-chart-->

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/traps-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/img/traps-light.svg">
    <img src="docs/img/traps-light.svg" width="640" alt="Grid for one problem: 7 known wrong answers down the side, 10 tests across the top, and a tick where a test catches the wrong answer. Every row has at least one tick.">
  </picture>
</p>

<!--/gen-->


`npm run build:problems` refuses to publish a problem unless it passes ten quality gates
([`docs/CONTENT.md`](docs/CONTENT.md) §4). The important ones:

- The reference solution and every alternative correct solution pass every test.
- **Every known wrong answer fails at least one test.** Each problem keeps <!--gen:traps-->4–23<!--/gen--> of them in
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
[`docs/CONTENT.md`](docs/CONTENT.md#contributing-a-problem) shows the folder and has the rules.

## Run it on your computer

You need Node 22 or newer.

```bash
npm ci
npm run build:problems
npm run dev
npm test
```

Run `build:problems` once before the first start. The site is then at `http://localhost:5173/`.

[`docs/COMMANDS.md`](docs/COMMANDS.md) has the rest.

## Read more

| Page | What is in it |
|---|---|
| [`STATUS.md`](STATUS.md) | Where the build is; read first |
| [`docs/PRODUCT.md`](docs/PRODUCT.md) | Pages, layout, filters, behaviour |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Engine, grading, storage, deploy, sign-in later |
| [`docs/CONTENT.md`](docs/CONTENT.md) | How problems and test cases are written |
| [`docs/DESIGN.md`](docs/DESIGN.md) | Theme and layout |
| [`docs/COMMANDS.md`](docs/COMMANDS.md) | Every command |
| [`docs/NEW-MACHINE.md`](docs/NEW-MACHINE.md) | Continue on a new machine |
| [`docs/PLAN.md`](docs/PLAN.md) | Chunked build plan |
| [`docs/brainstorming/`](docs/brainstorming/) | Names, decisions log |

## Licence

- **Code** (the site, build tools, configuration): [MIT](LICENSE).
- **Problem content** (everything in `problems/`: statements, datasets, solutions, hints,
  explanations): [CC BY 4.0](LICENSE-CONTENT). Reuse it freely, with credit.

<p align="center"><sub>Also by me: <a href="https://yaksh-patel.github.io/ml-guide/">ML Atlas</a> · <a href="https://yaksh-patel.github.io/case-atlas/">Case Atlas</a> · <a href="https://yaksh-patel.github.io">yaksh-patel.github.io</a></sub></p>

# Commands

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

After adding a problem, run `npx tsx tools/readme-images.ts`: it redraws the README's two charts and
fills in its counts from `problems/` (`--check` only says whether they are out of date).
`npx tsx tools/readme-shots.ts` takes the README's screenshots again from the live site.

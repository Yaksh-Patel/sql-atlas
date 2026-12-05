# Engine spike (chunk 1)

Throwaway measurements behind `docs/spikes/engine.md`. Kept because chunk 6 copies the working
pieces (`worker.js`, `main.js`) and so the numbers can be re-run on another machine.

```sh
cd spikes/engine
npm ci
node node-tests.mjs        # isolation, read-only, multi-statement, types, errors (Node)
node timeout-test.mjs      # statement_timeout in WASM (expect HUNG: it doesn't work)
npx vite build             # builds dist/ for the browser runs
node browser-tests.mjs     # load time, worker, submit, runaway + restart, Node/browser parity
node cpu-bench.mjs         # CPU-throttled engine timings (main-thread proxy)
node mem-bench.mjs         # renderer memory, one vs two engines
node selfdump-bench.mjs    # restart from a dumped data dir
node make-datadir.mjs && npx vite build && node variant-bench.mjs   # memory by start params
```

Browser scripts drive the system Chrome at `/Applications/Google Chrome.app` via
`playwright-core`; change `CHROME` / `executablePath` on another OS. `server.mjs` serves `dist/`
gzipped with GitHub Pages' cache header. Memory scripts read renderer RSS with `ps` (macOS/Linux).

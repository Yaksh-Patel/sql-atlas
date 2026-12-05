// Main-thread driver: exposes window.spike for Playwright to call.
import wasmUrl from '@electric-sql/pglite/pglite.wasm?url';
import initdbUrl from '@electric-sql/pglite/initdb.wasm?url';
import dataUrl from '@electric-sql/pglite/pglite.data?url';
import { SCHEMA, TESTS, USER_QUERY, TYPES_QUERY } from './fixtures.mjs';

const log = (...a) => { document.getElementById('log').textContent += '\n' + a.join(' '); };

function makeEngine() {
  const w = new Worker(new URL('./worker.js', import.meta.url), { type: 'module' });
  let seq = 0; const pending = new Map();
  const ready = new Promise((res) => {
    w.onmessage = ({ data }) => {
      if (data.ready) return res();
      const p = pending.get(data.id); pending.delete(data.id);
      data.ok ? p.res(data.result) : p.rej(Object.assign(new Error(data.error.message), data.error));
    };
  });
  const call = (type, args = {}, timeoutMs = 0) => new Promise((res, rej) => {
    const id = ++seq; pending.set(id, { res, rej });
    w.postMessage({ id, type, ...args });
    if (timeoutMs) setTimeout(() => { if (pending.has(id)) { pending.delete(id); rej(new Error('TIMEOUT')); } }, timeoutMs);
  });
  return { w, ready, call, terminate: () => w.terminate() };
}

let shared = null; // precompiled modules + fs bundle kept on the main thread
async function prepareShared() {
  const t0 = performance.now();
  const [wasmModule, initdbModule, fsBundle] = await Promise.all([
    WebAssembly.compileStreaming(fetch(wasmUrl)),
    WebAssembly.compileStreaming(fetch(initdbUrl)),
    fetch(dataUrl).then((r) => r.blob()),
  ]);
  shared = { wasmModule, initdbModule, fsBundle };
  return performance.now() - t0;
}

async function boot(useShared, extra = {}) {
  const t0 = performance.now();
  const e = makeEngine(); await e.ready;
  const tWorker = performance.now() - t0;
  const init = await e.call('init', { ...(useShared ? shared : {}), ...extra });
  const load = await e.call('load', { schema: SCHEMA, tests: TESTS });
  return { e, timing: { total: performance.now() - t0, workerStart: tWorker, ...init, ...load } };
}

window.spike = {
  async cold() { const { e, timing } = await boot(false); window._e = e; return timing; },
  async submitTimes(n = 5) { const out = []; for (let k = 0; k < n; k++) out.push(await window._e.call('submit', { sql: USER_QUERY })); return out; },
  async runSample() { return window._e.call('run', { i: 0, sql: USER_QUERY }); },
  async types() { return window._e.call('raw', { sql: TYPES_QUERY }); },
  async userQueryAll() { const out = []; for (let i = 0; i < TESTS.length; i++) out.push(await window._e.call('run', { i, sql: USER_QUERY })); return out; },
  async mainThreadResponsive(ms = 1500) {
    // count rAF frames while the worker runs a runaway query: proves the UI stays alive
    let frames = 0, on = true; const tick = () => { frames++; if (on) requestAnimationFrame(tick); }; requestAnimationFrame(tick);
    await new Promise((r) => setTimeout(r, ms)); on = false; return frames;
  },
  async runaway(sql, timeoutMs, useShared) {
    const t0 = performance.now();
    let err;
    try { await window._e.call('run', { i: 7, sql }, timeoutMs); } catch (x) { err = x.message; }
    const detected = performance.now() - t0;
    window._e.terminate();
    if (useShared && !shared) await prepareShared();
    const { e, timing } = await boot(useShared);
    window._e = e;
    const after = await e.call('run', { i: 0, sql: 'SELECT count(*) FROM orders' });
    return { err, detectedMs: detected, restart: timing, totalRecoveryMs: performance.now() - t0, afterRows: after.rows };
  },
  async prepareShared() { return prepareShared(); },
  async restartTimes(useShared, n = 3) {
    const out = [];
    for (let k = 0; k < n; k++) { window._e.terminate(); const { e, timing } = await boot(useShared); window._e = e; out.push(timing); }
    return out;
  },
};
log('main ready');
window.spikeReady = true;

// CPU-throttle proxy: CDP CPU throttling does not reach dedicated workers, so for slow-device
// numbers run the identical steps on the (throttled) main thread. Benchmark only.
window.spike.mainThreadBench = async () => {
  const { PGlite } = await import('@electric-sql/pglite');
  const t = {}; let t0 = performance.now();
  const db = new PGlite(); await db.waitReady; t.init = performance.now() - t0;
  const oids = await db.query('SELECT oid::int AS oid FROM pg_type');
  const parsers = Object.fromEntries(oids.rows.map((r) => [r.oid, (s) => s]));
  t0 = performance.now();
  for (let i = 0; i < TESTS.length; i++) await db.exec(`CREATE SCHEMA t${i}; SET search_path TO t${i};` + SCHEMA + TESTS[i]);
  t.load = performance.now() - t0;
  t.submits = [];
  for (let k = 0; k < 4; k++) {
    t0 = performance.now();
    for (let i = 0; i < TESTS.length; i++) {
      await db.exec(`BEGIN READ ONLY; SET LOCAL search_path TO t${i};`);
      await db.query('DECLARE user_q NO SCROLL CURSOR FOR ' + USER_QUERY, [], { parsers });
      await db.query('FETCH FORWARD 10001 FROM user_q', [], { parsers, rowMode: 'array' });
      await db.exec('ROLLBACK');
    }
    t.submits.push(performance.now() - t0);
  }
  await db.close();
  return t;
};

// Variant boots for the memory comparison: { dataDir: bool, initialMemory: bytes }
window.spike.bootVariant = async ({ dataDir, initialMemory, startParams }) => {
  const extra = {};
  if (dataDir) extra.dataDir = await fetch('./base-datadir.tgz').then((r) => r.blob());
  if (initialMemory) extra.initialMemory = initialMemory;
  if (startParams) extra.startParams = startParams;
  const { e, timing } = await boot(false, extra);
  window._e = e;
  const check = await e.call('submit', { sql: USER_QUERY });
  return { ...timing, submitMs: check.ms, rows: check.per.map((p) => p[0]) };
};

// Self-made data dir: boot with initdb, dump the clean dir before loading tests, reuse it for restarts.
window.spike.selfDump = async (compression) => {
  const DEF = ['--single','-F','-O','-j','-c','search_path=public','-c','exit_on_error=false','-c','log_checkpoints=false','-c','max_worker_processes=0','-c','max_parallel_workers=0','-c','max_parallel_workers_per_gather=0','-c','io_method=sync','-c','max_parallel_maintenance_workers=0','-c','shared_buffers=16MB','-c','max_connections=5'];
  const t0 = performance.now();
  const e = makeEngine(); await e.ready;
  const init = await e.call('init', { startParams: DEF });
  const d = await e.call('dump', { compression });
  const load = await e.call('load', { schema: SCHEMA, tests: TESTS });
  const firstReady = performance.now() - t0;
  e.terminate();
  const restarts = [];
  for (let k = 0; k < 3; k++) {
    const t1 = performance.now();
    const e2 = makeEngine(); await e2.ready;
    const i2 = await e2.call('init', { startParams: DEF, dataDir: d.blob });
    await e2.call('load', { schema: SCHEMA, tests: TESTS });
    const sub = await e2.call('submit', { sql: USER_QUERY });
    restarts.push({ total: performance.now() - t1, init: i2.initMs, rows: sub.per.map((p) => p[0]).join('') });
    window._e = e2; if (k < 2) e2.terminate();
  }
  return { firstReady, initMs: init.initMs, dumpMs: d.ms, dumpMB: d.size / 1e6, restarts };
};

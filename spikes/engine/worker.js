// Engine worker: one PGlite per worker; strategy B (schema per test) + read-only txn + cursor.
import { PGlite } from '@electric-sql/pglite';

let db, textParsers, nTests = 0;
const now = () => performance.now();

async function runOne(i, sql, limit = 10001) {
  await db.exec(`BEGIN READ ONLY; SET LOCAL search_path TO t${i};`);
  try {
    await db.query('DECLARE user_q NO SCROLL CURSOR FOR ' + sql, [], { parsers: textParsers });
    const r = await db.query(`FETCH FORWARD ${limit} FROM user_q`, [], { parsers: textParsers, rowMode: 'array' });
    return { columns: r.fields.map((f) => [f.name, f.dataTypeID]), rows: r.rows };
  } finally { await db.exec('ROLLBACK'); }
}

const handlers = {
  async init({ wasmModule, initdbModule, fsBundle, dataDir, initialMemory, startParams }) {
    const t0 = now();
    const opts = {};
    if (wasmModule) opts.pgliteWasmModule = wasmModule;
    if (initdbModule) opts.initdbWasmModule = initdbModule;
    if (fsBundle) opts.fsBundle = fsBundle;
    if (dataDir) opts.loadDataDir = dataDir;
    if (initialMemory) opts.initialMemory = initialMemory;
    if (startParams) opts.startParams = startParams;
    db = new PGlite(opts);
    await db.waitReady;
    const t1 = now();
    await db.exec("SET TimeZone = 'UTC'; SET DateStyle = 'ISO, YMD'; SET IntervalStyle = 'postgres'");
    const oids = await db.query('SELECT oid::int AS oid FROM pg_type');
    textParsers = Object.fromEntries(oids.rows.map((r) => [r.oid, (s) => s]));
    const v = (await db.query('SHOW server_version')).rows[0].server_version;
    return { initMs: t1 - t0, setupMs: now() - t1, version: v };
  },
  async dump({ compression = 'none' }) {
    const t0 = now(); const blob = await db.dumpDataDir(compression);
    return { ms: now() - t0, size: blob.size, blob };
  },
  async load({ schema, tests }) {
    const t0 = now();
    for (let i = 0; i < tests.length; i++)
      await db.exec(`DROP SCHEMA IF EXISTS t${i} CASCADE; CREATE SCHEMA t${i}; SET search_path TO t${i};` + schema + tests[i]);
    await db.exec('SET search_path TO public');
    nTests = tests.length;
    return { loadMs: now() - t0 };
  },
  async run({ i, sql }) { const t0 = now(); const r = await runOne(i, sql); return { ms: now() - t0, ...r }; },
  async submit({ sql }) {
    const t0 = now(), per = [];
    for (let i = 0; i < nTests; i++) { const s = now(); const r = await runOne(i, sql); per.push([r.rows.length, +(now() - s).toFixed(1)]); }
    return { ms: now() - t0, per };
  },
  async raw({ sql }) { const r = await db.query(sql, [], { parsers: textParsers, rowMode: 'array' }); return { columns: r.fields.map((f) => [f.name, f.dataTypeID]), rows: r.rows }; },
};

self.onmessage = async ({ data: { id, type, ...args } }) => {
  try { self.postMessage({ id, ok: true, result: await handlers[type](args) }); }
  catch (e) { self.postMessage({ id, ok: false, error: { message: e.message, position: e.position, code: e.code } }); }
};
self.postMessage({ ready: true });

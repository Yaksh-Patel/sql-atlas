// Child process: does statement_timeout fire inside single-user WASM Postgres?
import { PGlite } from '@electric-sql/pglite';
const db = new PGlite(); await db.waitReady;
const which = process.argv[2];
const sql = {
  series: 'SELECT count(*) FROM generate_series(1, 1000000000)',
  sleep: 'SELECT pg_sleep(5)',
  cross: 'SELECT count(*) FROM generate_series(1,100000) a, generate_series(1,100000) b',
}[which];
await db.exec("SET statement_timeout = '1s'");
const t0 = performance.now();
try { await db.query(sql); console.log(which, 'FINISHED without timeout in', (performance.now() - t0).toFixed(0), 'ms'); }
catch (e) { console.log(which, 'ERR after', (performance.now() - t0).toFixed(0), 'ms:', e.message); }
const r = await db.query('SELECT 1 AS ok'); console.log(which, 'db usable afterwards:', JSON.stringify(r.rows));
process.exit(0);

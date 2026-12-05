// Node-side experiments for the engine spike (ARCHITECTURE §3, questions 3, 5, 6, 7).
// Run: node node-tests.mjs  (the timeout question runs separately: node timeout-test.mjs)
import { PGlite } from '@electric-sql/pglite';
import { SCHEMA, TESTS, USER_QUERY, TYPES_QUERY } from './fixtures.mjs';

const ms = (t0) => (performance.now() - t0).toFixed(1) + ' ms';
const out = {};

// ---------- cold init ----------
let t0 = performance.now();
const db = new PGlite();
await db.waitReady;
out.initNode = ms(t0);
console.log('init (node):', out.initNode);
const v = await db.query('select version()');
console.log('version:', v.rows[0].version);

// ---------- Q6: single statement via query() ----------
console.log('\n== Q6 multiple statements via query()');
for (const sql of ['SELECT 1 AS x;', 'SELECT 1 AS x; -- trailing comment', 'SELECT 1; SELECT 2',
  '-- only a comment', '', 'SELECT 1 AS x;;', '/* block */ SELECT 1 AS x']) {
  try { const r = await db.query(sql); console.log(JSON.stringify(sql).padEnd(40), 'OK rows=', JSON.stringify(r.rows)); }
  catch (e) { console.log(JSON.stringify(sql).padEnd(40), 'ERR', e.message); }
}

// ---------- isolation strategies ----------
async function strategyA(user) { // fresh load inside a transaction per test
  const res = [];
  for (const data of TESTS) {
    await db.exec('DROP SCHEMA IF EXISTS t CASCADE');
    await db.exec('BEGIN; CREATE SCHEMA t; SET LOCAL search_path TO t;' + SCHEMA + data);
    await db.exec('SET TRANSACTION READ ONLY');
    try { res.push((await db.query(user)).rows.length); } catch (e) { res.push('ERR ' + e.message); }
    await db.exec('ROLLBACK');
  }
  return res;
}

async function loadSchemasB() { // every test preloaded into its own schema, once per problem
  for (let i = 0; i < TESTS.length; i++) {
    await db.exec(`DROP SCHEMA IF EXISTS t${i} CASCADE; CREATE SCHEMA t${i}; SET search_path TO t${i};` + SCHEMA + TESTS[i]);
  }
  await db.exec('SET search_path TO public');
}
async function runB(i, user, { cursor = false, limit = 10001 } = {}) {
  await db.exec(`BEGIN READ ONLY; SET LOCAL search_path TO t${i};`);
  try {
    if (!cursor) return (await db.query(user)).rows;
    await db.query('DECLARE user_q NO SCROLL CURSOR FOR ' + user);
    return (await db.query(`FETCH FORWARD ${limit} FROM user_q`)).rows;
  } finally {
    await db.exec('ROLLBACK');
  }
}
async function strategyB(user, opts) {
  const res = [];
  for (let i = 0; i < TESTS.length; i++) {
    try { res.push((await runB(i, user, opts)).length); } catch (e) { res.push('ERR ' + e.message); }
  }
  return res;
}

console.log('\n== Q3 isolation (8 tests: 7 x 3 tables x 50 rows + 1 x 5,000-row orders)');
for (let k = 0; k < 3; k++) { t0 = performance.now(); const r = await strategyA(USER_QUERY); console.log(`A fresh-load per test  run${k}`, ms(t0), JSON.stringify(r)); }
t0 = performance.now(); await loadSchemasB(); out.loadB = ms(t0); console.log('B preload 8 schemas   ', out.loadB);
for (let k = 0; k < 3; k++) { t0 = performance.now(); const r = await strategyB(USER_QUERY); console.log(`B schema per test     run${k}`, ms(t0), JSON.stringify(r)); }
for (let k = 0; k < 3; k++) { t0 = performance.now(); const r = await strategyB(USER_QUERY, { cursor: true }); console.log(`B + cursor            run${k}`, ms(t0), JSON.stringify(r)); }

// C: clone a loaded db per test
{
  const base = new PGlite(); await base.waitReady;
  await base.exec(SCHEMA + TESTS[7]);
  const times = [];
  for (let k = 0; k < 3; k++) { t0 = performance.now(); const c = await base.clone(); times.push(ms(t0)); const r = await c.query(USER_QUERY); await c.close(); }
  console.log('C clone() of a loaded db (one clone per test):', times.join(', '));
  t0 = performance.now(); const dump = await base.dumpDataDir('gzip'); console.log('C dumpDataDir(gzip):', ms(t0), (dump.size / 1e6).toFixed(2) + ' MB');
  t0 = performance.now(); const fromDump = new PGlite({ loadDataDir: dump }); await fromDump.waitReady; console.log('C new PGlite({loadDataDir}):', ms(t0));
  await fromDump.close(); await base.close();
}

// ---------- Q5: write protection ----------
console.log('\n== Q5 write protection (strategy B, each attack then orders count in t0)');
const attacks = [
  'DROP TABLE orders', 'UPDATE orders SET amount = 0', 'DELETE FROM orders', 'COMMIT; DELETE FROM orders',
  'COMMIT', 'WITH d AS (DELETE FROM orders RETURNING *) SELECT count(*) FROM d', 'CREATE TEMP TABLE x AS SELECT 1',
  'SET transaction_read_only = off', "SELECT set_config('transaction_read_only','off',true)",
  'TRUNCATE orders', 'ALTER TABLE orders DROP COLUMN amount', "DO $$ BEGIN DELETE FROM orders; END $$",
  'SET search_path TO t7', 'INSERT INTO orders VALUES (999999,1,1,1,1,now(),true)',
];
const before = (await runB(0, 'SELECT count(*)::int AS n, sum(amount)::text AS s FROM orders'))[0];
for (const a of attacks) {
  let msg;
  try { await runB(0, a); msg = 'ran without error'; } catch (e) { msg = 'ERR ' + e.message; }
  // also try the cursor path, which only allows SELECT/VALUES
  let cmsg;
  try { await runB(0, a, { cursor: true }); cmsg = 'ran'; } catch (e) { cmsg = 'ERR ' + e.message.slice(0, 60); }
  const after = (await runB(0, 'SELECT count(*)::int AS n, sum(amount)::text AS s FROM orders'))[0];
  const intact = after.n === before.n && after.s === before.s;
  console.log((intact ? 'intact ' : 'BROKEN ') + a.padEnd(62).slice(0, 62), '|', msg.slice(0, 70), '| cursor:', cmsg);
}
// Did any attack leave a transaction open or change session state?
const sp = await db.query('SHOW search_path'); console.log('session search_path afterwards:', sp.rows[0].search_path);

// ---------- Q7: type mapping ----------
console.log('\n== Q7 types (query() default parsers)');
const tr = await db.query(TYPES_QUERY);
for (const f of tr.fields) {
  const val = tr.rows[0][f.name];
  console.log(f.name.padEnd(5), String(f.dataTypeID).padEnd(5), (val === null ? 'null' : val.constructor.name).padEnd(8), JSON.stringify(val, (k, x) => typeof x === 'bigint' ? x.toString() + 'n' : x));
}
console.log('\n== Q7 types (rowMode array, all parsers = text)');
const textParsers = Object.fromEntries(tr.fields.map((f) => [f.dataTypeID, (s) => s]));
const tr2 = await db.query(TYPES_QUERY, [], { parsers: textParsers });
console.log(JSON.stringify(tr2.rows[0]));

// ---------- error shape ----------
console.log('\n== error object');
try { await runB(0, 'SELECT custmer_id\nFROM orders'); } catch (e) {
  console.log(Object.fromEntries(Object.entries(e).filter(([k]) => ['message', 'severity', 'code', 'position', 'hint', 'detail'].includes(k))));
}
try { await runB(0, 'SELECT custmer_id\nFROM orders', { cursor: true }); } catch (e) {
  console.log('via cursor:', e.message, 'position', e.position, '(prefix len', 'DECLARE user_q NO SCROLL CURSOR FOR '.length + ')');
}
try { await runB(0, 'SELEC 1'); } catch (e) { console.log('syntax:', e.message, 'position', e.position); }

// ---------- result size guard ----------
console.log('\n== huge result');
t0 = performance.now();
const big = await runB(7, 'SELECT o1.order_id, o2.order_id FROM orders o1, orders o2', { cursor: true, limit: 10001 });
console.log('cursor FETCH 10001 from a 25M-row cross join:', big.length, 'rows in', ms(t0));

await db.close();

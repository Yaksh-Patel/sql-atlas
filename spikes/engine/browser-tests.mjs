// Drives the built spike in real Chrome with throttling. Questions 1, 2, 3, 4, 8.
import { chromium } from 'playwright-core';
import { PGlite } from '@electric-sql/pglite';
import { start } from './server.mjs';
import { SCHEMA, TESTS, USER_QUERY, TYPES_QUERY } from './fixtures.mjs';

const CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const PORT = 4610, URL_ = `http://localhost:${PORT}/index.html`;
const srv = await start(PORT);
const browser = await chromium.launch({ executablePath: CHROME, headless: true });
const f1 = (x) => Math.round(x);

const NETS = {
  none: null,
  '10Mbps': { latency: 40, downloadThroughput: 10e6 / 8, uploadThroughput: 5e6 / 8 },
  'slow4G': { latency: 150, downloadThroughput: 1.6e6 / 8, uploadThroughput: 750e3 / 8 },
};

async function newPage({ net = 'none', cpu = 1, ctx } = {}) {
  ctx = ctx || await browser.newContext();
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Network.enable');
  if (NETS[net]) await cdp.send('Network.emulateNetworkConditions', { offline: false, ...NETS[net] });
  if (cpu > 1) await cdp.send('Emulation.setCPUThrottlingRate', { rate: cpu });
  let bytes = 0; cdp.on('Network.loadingFinished', (e) => { bytes += e.encodedDataLength; });
  // worker requests are not on the page target: count via response sizes too
  const sizes = []; page.on('response', async (r) => { const h = await r.allHeaders(); sizes.push([r.url().split('/').pop(), h['content-length'] ? +h['content-length'] : null, h['content-encoding'] || '']); });
  return { ctx, page, cdp, bytes: () => bytes, sizes };
}

async function coldBoot(opts) {
  const s = await newPage(opts);
  const t0 = Date.now();
  await s.page.goto(URL_);
  await s.page.waitForFunction('window.spikeReady === true');
  const timing = await s.page.evaluate(() => window.spike.cold());
  return { ...s, wall: Date.now() - t0, timing };
}

console.log('\n== Q1/Q2 cold load (fresh profile), engine ready = worker up + PGlite init + 8 test schemas loaded');
for (const [net, cpu] of [['none', 1], ['none', 4], ['10Mbps', 2], ['slow4G', 4]]) {
  const s = await coldBoot({ net, cpu });
  console.log(`net=${net.padEnd(7)} cpu=${cpu}x  wall ${f1(s.wall)} ms | worker ${f1(s.timing.workerStart)} init ${f1(s.timing.initMs)} setup ${f1(s.timing.setupMs)} load ${f1(s.timing.loadMs)} | pg ${s.timing.version}`);
  if (net === 'none' && cpu === 1) {
    console.log('  transfers:', JSON.stringify(s.sizes.filter((x) => /wasm|data|worker|index/.test(x[0])).map(([n, l, e]) => `${n} ${l ? (l / 1e6).toFixed(2) + 'MB' : '?'} ${e}`)));
    // second visit: same context = same HTTP cache
    const p2 = await s.ctx.newPage(); const t0 = Date.now(); await p2.goto(URL_); await p2.waitForFunction('window.spikeReady === true');
    const tm = await p2.evaluate(() => window.spike.cold());
    console.log(`  second visit (HTTP cache): wall ${Date.now() - t0} ms | init ${f1(tm.initMs)} load ${f1(tm.loadMs)}`);
  }
  if (net === '10Mbps') { const p2 = await s.ctx.newPage(); const cdp = await s.ctx.newCDPSession(p2); await cdp.send('Network.enable'); await cdp.send('Network.emulateNetworkConditions', { offline: false, ...NETS[net] }); await cdp.send('Emulation.setCPUThrottlingRate', { rate: cpu }); const t0 = Date.now(); await p2.goto(URL_); await p2.waitForFunction('window.spikeReady === true'); await p2.evaluate(() => window.spike.cold()); console.log(`  second visit at 10Mbps/2x: wall ${Date.now() - t0} ms`); }
  await s.ctx.close();
}

console.log('\n== Q3 submit (8 tests incl. one 5,000-row) and run (sample only) in the browser worker');
for (const cpu of [1, 2, 4]) {
  const s = await coldBoot({ cpu });
  const subs = await s.page.evaluate(() => window.spike.submitTimes(5));
  const run = await s.page.evaluate(() => window.spike.runSample());
  console.log(`cpu=${cpu}x submit ms: ${subs.map((x) => f1(x.ms)).join(', ')} | per-test (last): ${JSON.stringify(subs[4].per.map((p) => p[1]))} | run: ${run.ms.toFixed(1)} ms`);
  await s.ctx.close();
}

console.log('\n== Q4 runaway query: main thread kills the worker after 3 s and restarts');
{
  const s = await coldBoot({ cpu: 1 });
  const framesP = s.page.evaluate(() => window.spike.mainThreadResponsive(2000));
  const rP = s.page.evaluate(() => window.spike.runaway('SELECT count(*) FROM generate_series(1, 1000000000)', 3000, false));
  console.log('rAF frames during 2 s of runaway query (60 = alive):', await framesP);
  const r = await rP;
  console.log(`series: err=${r.err} detected ${f1(r.detectedMs)} ms, restart (plain) ${f1(r.restart.total)} ms [init ${f1(r.restart.initMs)} load ${f1(r.restart.loadMs)}], next query ok: ${JSON.stringify(r.afterRows)}`);
  const plain = await s.page.evaluate(() => window.spike.restartTimes(false, 3));
  console.log('restart plain (HTTP-cached files) ms:', plain.map((t) => f1(t.total)).join(', '));
  const prep = await s.page.evaluate(() => window.spike.prepareShared());
  console.log('prepare shared modules once:', f1(prep), 'ms');
  const shared = await s.page.evaluate(() => window.spike.restartTimes(true, 3));
  console.log('restart with precompiled modules + fs bundle ms:', shared.map((t) => `${f1(t.total)} (init ${f1(t.initMs)})`).join(', '));
  const r2 = await s.page.evaluate(() => window.spike.runaway('SELECT count(*) FROM orders a, orders b, orders c', 3000, true));
  console.log(`cartesian: err=${r2.err} total recovery ${f1(r2.totalRecoveryMs)} ms, next query ok: ${JSON.stringify(r2.afterRows)}`);
  await s.ctx.close();
}
{
  const s = await coldBoot({ cpu: 4 });
  await s.page.evaluate(() => window.spike.prepareShared());
  const plain = await s.page.evaluate(() => window.spike.restartTimes(false, 2));
  const shared = await s.page.evaluate(() => window.spike.restartTimes(true, 2));
  console.log(`cpu=4x restart plain ${plain.map((t) => f1(t.total)).join(', ')} ms | shared ${shared.map((t) => f1(t.total)).join(', ')} ms`);
  await s.ctx.close();
}

console.log('\n== Q8 browser vs Node parity (text parsers, UTC)');
{
  const s = await coldBoot({});
  const bTypes = await s.page.evaluate(() => window.spike.types());
  const bAll = await s.page.evaluate(() => window.spike.userQueryAll());
  // Node side: identical procedure
  const db = new PGlite(); await db.waitReady;
  await db.exec("SET TimeZone = 'UTC'; SET DateStyle = 'ISO, YMD'; SET IntervalStyle = 'postgres'");
  const oids = await db.query('SELECT oid::int AS oid FROM pg_type');
  const parsers = Object.fromEntries(oids.rows.map((r) => [r.oid, (x) => x]));
  for (let i = 0; i < TESTS.length; i++) await db.exec(`CREATE SCHEMA t${i}; SET search_path TO t${i};` + SCHEMA + TESTS[i]);
  const nTypes = await db.query(TYPES_QUERY, [], { parsers, rowMode: 'array' });
  const nAll = [];
  for (let i = 0; i < TESTS.length; i++) {
    await db.exec(`BEGIN READ ONLY; SET LOCAL search_path TO t${i};`);
    await db.query('DECLARE user_q NO SCROLL CURSOR FOR ' + USER_QUERY, [], { parsers });
    const r = await db.query('FETCH FORWARD 10001 FROM user_q', [], { parsers, rowMode: 'array' });
    nAll.push(r.rows); await db.exec('ROLLBACK');
  }
  const same = JSON.stringify(bTypes.rows) === JSON.stringify(nTypes.rows);
  console.log('types identical:', same); if (!same) { console.log(' browser', JSON.stringify(bTypes.rows)); console.log(' node   ', JSON.stringify(nTypes.rows)); }
  console.log('browser types row:', JSON.stringify(bTypes.rows[0]));
  console.log('8-test user query results identical:', JSON.stringify(bAll.map((x) => x.rows)) === JSON.stringify(nAll), '| rows per test:', bAll.map((x) => x.rows.length).join(','));
  const hasMs = await s.page.evaluate(() => crossOriginIsolated);
  console.log('crossOriginIsolated (not required):', hasMs);
  await db.close(); await s.ctx.close();
}

await browser.close(); srv.close();

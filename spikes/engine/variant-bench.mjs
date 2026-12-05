import { chromium } from 'playwright-core';
import { execSync } from 'node:child_process';
import { start } from './server.mjs';
const srv = await start(4613);
const rss = () => execSync('ps -axo rss,command').toString().split('\n')
  .filter((l) => l.includes('--type=renderer') && l.includes('playwright')).map((l) => +l.trim().split(/\s+/)[0] / 1024).reduce((a, b) => Math.max(a, b), 0);
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
const DEF = ['--single','-F','-O','-j','-c','search_path=public','-c','exit_on_error=false','-c','log_checkpoints=false','-c','max_worker_processes=0','-c','max_parallel_workers=0','-c','max_parallel_workers_per_gather=0','-c','io_method=sync','-c','max_parallel_maintenance_workers=0'];
const variants = [
  ['prebuilt data dir', { dataDir: true }],
  ['+ shared_buffers=16MB', { dataDir: true, startParams: [...DEF, '-c', 'shared_buffers=16MB'] }],
  ['+ shared_buffers=16MB, max_conn=5', { dataDir: true, startParams: [...DEF, '-c', 'shared_buffers=16MB', '-c', 'max_connections=5'] }],
  ['+ above, initialMemory 64MB', { dataDir: true, initialMemory: 64 * 1024 * 1024, startParams: [...DEF, '-c', 'shared_buffers=16MB', '-c', 'max_connections=5'] }],
];
for (const [name, v] of variants) {
  const times = [];
  let mem;
  for (let k = 0; k < 2; k++) { // k=0 cold-ish (fresh browser), k=1 cached
    const browser = await chromium.launch({ executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', headless: true, args: ['--renderer-process-limit=1'] });
    const page = await browser.newPage();
    await page.goto('http://localhost:4613/index.html'); await page.waitForFunction('window.spikeReady === true');
    await wait(300); const base = rss();
    const t = await Promise.race([page.evaluate((v) => window.spike.bootVariant(v), v), wait(45000).then(() => null)]);
    if (!t) { times.push('HUNG (>45 s)'); await browser.close(); break; }
    await wait(1500); mem = rss() - base;
    times.push(`init ${Math.round(t.initMs)} total ${Math.round(t.total)} submit ${Math.round(t.submitMs)} rows ${t.rows.join('')}`);
    await browser.close();
  }
  console.log(name.padEnd(36), `+${mem === undefined ? "?" : mem.toFixed(0)} MB |`, times.join(' || '));
}
srv.close();

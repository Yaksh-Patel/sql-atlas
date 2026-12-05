import { chromium } from 'playwright-core';
import { execSync } from 'node:child_process';
import { start } from './server.mjs';
const srv = await start(4612);
const browser = await chromium.launch({ executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', headless: true, args: ['--renderer-process-limit=1'] });
const rss = () => execSync('ps -axo rss,command').toString().split('\n')
  .filter((l) => l.includes('--type=renderer') && l.includes('playwright')).map((l) => +l.trim().split(/\s+/)[0] / 1024)
  .reduce((a, b) => Math.max(a, b), 0);
const page = await browser.newPage();
await page.goto('http://localhost:4612/index.html'); await page.waitForFunction('window.spikeReady === true');
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
await wait(500); console.log('renderer RSS, page only:', rss().toFixed(0), 'MB');
await page.evaluate(() => window.spike.cold()); await wait(1500); console.log('after engine boot + 8 schemas:', rss().toFixed(0), 'MB');
// a second worker = a hot standby
await page.evaluate(async () => { const e1 = window._e; await window.spike.cold(); window._keep = e1; }); await wait(1500);
console.log('with a second (standby) engine:', rss().toFixed(0), 'MB');
await page.evaluate(() => { window._keep.terminate(); }); await wait(2000);
console.log('after terminating one:', rss().toFixed(0), 'MB');
await browser.close(); srv.close();

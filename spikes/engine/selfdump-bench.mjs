import { chromium } from 'playwright-core';
import { start } from './server.mjs';
const srv = await start(4614);
const browser = await chromium.launch({ executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', headless: true });
for (const c of ['none', 'gzip']) {
  const page = await browser.newPage();
  await page.goto('http://localhost:4614/index.html'); await page.waitForFunction('window.spikeReady === true');
  const r = await page.evaluate((c) => window.spike.selfDump(c), c);
  console.log(`dump=${c}: first ready ${Math.round(r.firstReady)} ms (init ${Math.round(r.initMs)}, dump ${Math.round(r.dumpMs)} ms, ${r.dumpMB.toFixed(1)} MB) | restarts from it: ${r.restarts.map((x) => `${Math.round(x.total)} ms (init ${Math.round(x.init)}) rows ${x.rows}`).join('; ')}`);
  await page.close();
}
await browser.close(); srv.close();

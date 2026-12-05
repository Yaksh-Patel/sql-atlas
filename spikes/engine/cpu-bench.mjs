import { chromium } from 'playwright-core';
import { start } from './server.mjs';
const srv = await start(4611);
const browser = await chromium.launch({ executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', headless: true });
for (const cpu of [1, 2, 4, 6]) {
  const ctx = await browser.newContext(); const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  await page.goto('http://localhost:4611/index.html'); await page.waitForFunction('window.spikeReady === true');
  await page.evaluate(() => window.spike.mainThreadBench()); // warm the HTTP cache + compile once
  if (cpu > 1) await cdp.send('Emulation.setCPUThrottlingRate', { rate: cpu });
  const t = await page.evaluate(() => window.spike.mainThreadBench());
  console.log(`cpu=${cpu}x init ${Math.round(t.init)} ms | load 8 schemas ${Math.round(t.load)} ms | submit ${t.submits.map(Math.round).join(', ')} ms`);
  await ctx.close();
}
await browser.close(); srv.close();

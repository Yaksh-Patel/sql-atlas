import { spawn } from 'node:child_process';
for (const w of ['sleep', 'series', 'cross']) {
  await new Promise((res) => {
    const t0 = Date.now();
    const p = spawn(process.execPath, ['timeout-child.mjs', w], { stdio: ['ignore', 'pipe', 'pipe'] });
    p.stdout.on('data', (d) => process.stdout.write(d));
    const kill = setTimeout(() => { console.log(w, 'HUNG: killed by parent after', Date.now() - t0, 'ms'); p.kill('SIGKILL'); }, 25000);
    p.on('exit', () => { clearTimeout(kill); res(); });
  });
}

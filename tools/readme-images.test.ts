import { spawnSync } from 'node:child_process';
import { expect, test } from 'vitest';

// The README's counts and charts come from problems/. If this fails, run
// `npx tsx tools/readme-images.ts` and commit what it changes (docs/CONTENT.md).
test('the README counts and charts match the problems', () => {
	const run = spawnSync(process.execPath, ['--import', 'tsx', 'tools/readme-images.ts', '--check'], { encoding: 'utf8' });
	expect(run.stderr).toBe('');
	expect(run.status).toBe(0);
});

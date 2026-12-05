/**
 * npm run build:problems [-- --problems <dir>] [--out <dir>] [--check] [--matrix]
 *
 * Validates every problem, runs its solutions and traps in PGlite, enforces the quality gates in
 * docs/CONTENT.md §4, and writes the compiled JSON (default static/data/). Exits 1 on any error.
 */
import { parseArgs } from 'node:util';
import { buildProblems, type Issue } from './lib/build';

const { values } = parseArgs({
	options: {
		problems: { type: 'string', default: 'problems' },
		out: { type: 'string', default: 'static/data' },
		check: { type: 'boolean', default: false },
		/** Print which tests catch each trap. */
		matrix: { type: 'boolean', default: false }
	}
});

const t0 = performance.now();
const report = await buildProblems({ problemsDir: values.problems, outDir: values.check ? null : values.out });
const secs = ((performance.now() - t0) / 1000).toFixed(1);

const tty = process.stdout.isTTY;
const paint = (code: number, s: string) => (tty ? `\x1b[${code}m${s}\x1b[0m` : s);
const line = (mark: string, i: Issue) => console.log(`${mark} ${i.file}: ${i.message}`);

for (const s of report.summaries) {
	console.log(
		`${paint(32, '✓')} ${s.folder.padEnd(48)} ${s.difficulty.padEnd(6)} ${s.tests} tests · ${s.traps} traps caught · ${s.alts} alt`
	);
	if (values.matrix) {
		for (const c of s.catches) console.log(`    ${c.trap.padEnd(28)} fails ${c.tests.join(', ')}`);
	}
}
for (const w of report.warnings) line(paint(33, '⚠'), w);
for (const e of report.errors) line(paint(31, '✗'), e);

const n = report.errors.length;
const where = values.check ? '(check only, nothing written)' : n ? '(nothing written)' : `→ ${values.out}/`;
console.log(
	`\n${report.summaries.length} problems built, ${n} error${n === 1 ? '' : 's'}, ` +
		`${report.warnings.length} warning${report.warnings.length === 1 ? '' : 's'} in ${secs} s ${where}`
);
process.exit(n ? 1 : 0);

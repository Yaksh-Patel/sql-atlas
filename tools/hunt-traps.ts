/**
 * npm run hunt:traps -- --candidates <dir> [--problems <dir>] [--only 0001,0042] [--json <file>]
 *
 * Trap hunting (PLAN chunk 19). Runs candidate wrong answers against a problem's hidden tests, the
 * way the build runs traps, and reports every candidate that passes: each one is a missing test.
 *
 * Layout: `<candidates>/<NNNN-slug>/<name>.sql`, one wrong query per file. Leading `--` lines are
 * the candidate's note (what the mistake is); they are printed with any candidate that passes.
 *
 * Verdicts per candidate:
 *   HOLE      passes every test: no hidden test catches this wrong answer.
 *   ORDER     passes every test as loaded, but fails one with the rows inserted in reverse order.
 *             The browser runs the tests as loaded, so it is still accepted: also a hole, one that
 *             a tie or a row-order test would catch.
 *   caught    fails at least one test (lists them).
 *   error     errors on the sample: not a wrong answer, just broken SQL (fix or drop it).
 *
 * Nothing here can stop a runaway query (PGlite runs in this process): keep candidates on the
 * same small data the reference uses. Exits 1 if any HOLE or ORDER is found.
 */
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { basename, dirname, join } from 'node:path';
import { parseArgs } from 'node:util';
import { PGlite } from '@electric-sql/pglite';
import { dropSchema, loadSchema, openSession, runInSchema, START_PARAMS, type ResultSet } from '../src/lib/engine/session';
import { compare, type CompareOptions } from '../src/lib/grader/compare';
import { grade, reverseRows, splitNote } from './lib/build';
import { listProblemDirs, loadTaxonomy, readProblem, type Issue } from './lib/source';

const { values } = parseArgs({
	options: {
		candidates: { type: 'string', default: '_hunt' },
		problems: { type: 'string', default: 'problems' },
		/** Comma-separated problem ids or folder prefixes, e.g. `0001,0042`. */
		only: { type: 'string' },
		json: { type: 'string' },
		/** Print caught candidates too, not just holes and errors. */
		verbose: { type: 'boolean', default: false }
	}
});

type Verdict = 'HOLE' | 'ORDER' | 'caught' | 'error';
interface Result {
	problem: string;
	candidate: string;
	verdict: Verdict;
	note: string;
	/** Tests that catch it (caught), or the sample's error message (error). */
	detail: string[];
}

const tty = process.stdout.isTTY;
const paint = (code: number, s: string) => (tty ? `\x1b[${code}m${s}\x1b[0m` : s);
const fail = (msg: string): never => {
	console.error(msg);
	process.exit(2);
};

if (!existsSync(values.candidates)) fail(`No candidates folder at ${values.candidates}`);
const only = values.only?.split(',').map((s) => s.trim()).filter(Boolean);

const issues: Issue[] = [];
const taxonomy = loadTaxonomy(join(values.problems, '_taxonomy.yaml'), issues) ?? fail('Taxonomy failed to load');
const domainsDir = join(values.problems, '_domains');
const problemDirs = new Map(listProblemDirs(values.problems, issues).map((d) => [basename(d), d]));

const candidateDirs = readdirSync(values.candidates, { withFileTypes: true })
	.filter((d) => d.isDirectory() && /^\d{4}-/.test(d.name))
	.map((d) => d.name)
	.filter((name) => !only || only.some((o) => name.startsWith(o)))
	.sort();
if (!candidateDirs.length) fail(`No candidate folders (NNNN-slug/) in ${values.candidates}${only ? ' matching --only' : ''}`);

const results: Result[] = [];
const session = await openSession(new PGlite({ startParams: START_PARAMS }));
const t0 = performance.now();

try {
	for (const folder of candidateDirs) {
		const dir = problemDirs.get(folder);
		if (!dir) {
			console.log(`${paint(33, '⚠')} ${folder}: no problem folder with this name in ${values.problems}; skipped`);
			continue;
		}
		const p = await readProblem(dir, taxonomy, domainsDir, issues);
		if (!p) {
			console.log(`${paint(31, '✗')} ${folder}: problem doesn't read (run build:problems)`);
			continue;
		}
		const files = readdirSync(join(values.candidates, folder))
			.filter((f) => f.endsWith('.sql'))
			.sort();
		if (!files.length) continue;

		const opts: CompareOptions = {
			ordered: p.fm.ordered,
			compareColumnNames: p.fm.compare_column_names,
			floatTolerance: p.fm.float_tolerance
		};
		const schemas: string[] = [];
		try {
			const expected: ResultSet[] = [];
			for (const [i, t] of p.tests.entries()) {
				schemas.push(`t${i}`, `r${i}`);
				await loadSchema(session, `t${i}`, p.schema.sql, t.sql);
				await loadSchema(session, `r${i}`, p.schema.sql, t.sql);
				await reverseRows(session, `r${i}`);
				expected.push(await runInSchema(session, `t${i}`, p.solution.sql));
			}

			const counts: Record<Verdict, number> = { HOLE: 0, ORDER: 0, caught: 0, error: 0 };
			const lines: string[] = [];
			for (const f of files) {
				const { note, sql } = splitNote(readFileSync(join(values.candidates, folder, f), 'utf8'));
				const name = basename(f, '.sql');
				const graded = [];
				for (let i = 0; i < p.tests.length; i++) graded.push(await grade(session, i, sql, expected[i], opts));
				let r: Result;
				if (graded[0].error) {
					r = { problem: folder, candidate: name, verdict: 'error', note, detail: [graded[0].message] };
				} else {
					const failing = graded.flatMap((g, i) => (g.pass ? [] : [p.tests[i].id]));
					if (failing.length) {
						r = { problem: folder, candidate: name, verdict: 'caught', note, detail: failing };
					} else {
						// Passes as loaded. Does it still pass with every table's rows reversed?
						const reversed: string[] = [];
						for (const [i, t] of p.tests.entries()) {
							try {
								const got = await runInSchema(session, `r${i}`, sql);
								if (!compare(got, expected[i], opts).pass) reversed.push(t.id);
							} catch {
								reversed.push(t.id);
							}
						}
						r = reversed.length
							? { problem: folder, candidate: name, verdict: 'ORDER', note, detail: reversed }
							: { problem: folder, candidate: name, verdict: 'HOLE', note, detail: [] };
					}
				}
				results.push(r);
				counts[r.verdict]++;
				if (r.verdict === 'HOLE') lines.push(`    ${paint(31, 'HOLE ')} ${name}${note ? `: ${note}` : ''}`);
				else if (r.verdict === 'ORDER')
					lines.push(`    ${paint(31, 'ORDER')} ${name} (fails only reversed: ${r.detail.join(', ')})${note ? `: ${note}` : ''}`);
				else if (r.verdict === 'error') lines.push(`    ${paint(33, 'error')} ${name}: ${r.detail[0]}`);
				else if (values.verbose) lines.push(`    ${paint(32, 'caught')} ${name} by ${r.detail.join(', ')}`);
			}
			const holes = counts.HOLE + counts.ORDER;
			const mark = holes ? paint(31, '✗') : counts.error ? paint(33, '⚠') : paint(32, '✓');
			console.log(
				`${mark} ${folder.padEnd(48)} ${files.length} candidates · ${counts.caught} caught · ` +
					`${holes} hole${holes === 1 ? '' : 's'} · ${counts.error} error${counts.error === 1 ? '' : 's'}`
			);
			for (const l of lines) console.log(l);
		} finally {
			for (const s of schemas) await dropSchema(session, s);
		}
	}
} finally {
	await session.db.close();
}

for (const i of issues) console.log(`${paint(31, '✗')} ${i.file}: ${i.message}`);

const n = (v: Verdict) => results.filter((r) => r.verdict === v).length;
const holes = n('HOLE') + n('ORDER');
console.log(
	`\n${results.length} candidates in ${candidateDirs.length} problems: ${n('caught')} caught, ` +
		`${holes} hole${holes === 1 ? '' : 's'} (${n('ORDER')} order-only), ${n('error')} error${n('error') === 1 ? '' : 's'} ` +
		`in ${((performance.now() - t0) / 1000).toFixed(1)} s`
);
if (values.json) {
	mkdirSync(dirname(values.json), { recursive: true });
	writeFileSync(values.json, JSON.stringify(results, null, '\t') + '\n');
}
process.exit(holes ? 1 : 0);

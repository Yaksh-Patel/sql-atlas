import { beforeAll, describe, expect, it } from 'vitest';
import { readdirSync } from 'node:fs';
import { buildProblems, markdown, splitNote, type BuildReport } from './lib/build';
import { checkPlans, loadPlans, type Issue } from './lib/source';

const messagesFor = (report: BuildReport, fileStart: string) =>
	report.errors.filter((e) => e.file.startsWith(fileStart)).map((e) => `${e.file.slice(fileStart.length)}: ${e.message}`);

describe('the problem set', () => {
	let report: BuildReport;
	beforeAll(async () => {
		// Gate 10 (speed) is off here: CI's "Compile problems" step enforces it once, and timing
		// inside a test run that shares the CPU with other test files only adds flakes.
		report = await buildProblems({ problemsDir: 'problems', outDir: null, maxQueryMs: Infinity });
	}, 120_000); // builds every problem: ~5 s on a Mac, longer on CI, and it grows with the set

	it('pass every quality gate without warnings', () => {
		expect(report.errors).toEqual([]);
		expect(report.warnings).toEqual([]);
		expect(new Set(report.problems.map((p) => p.meta.difficulty))).toEqual(new Set(['easy', 'medium', 'hard']));
	});

	it('compute the expected sample output as Postgres text', () => {
		const p = report.problems.find((x) => x.meta.slug === 'delivered-revenue-by-payment-method')!;
		const sample = p.tests[0].expected;
		expect(sample.columns.map((c) => c.name)).toEqual(['payment_method', 'orders', 'revenue']);
		expect([...sample.rows].sort()).toEqual([
			['card', '3', '410.25'],
			['gift_card', '1', '35.00'],
			['paypal', '2', '110.00'],
			['unknown', '1', '22.00']
		]);
	});

	it('keep the order of an ordered problem and read dates as text', () => {
		const p = report.problems.find((x) => x.meta.slug === 'longest-activity-streak')!;
		expect(p.meta.ordered).toBe(true);
		expect(p.tests[0].expected.rows).toEqual([
			['2', '2024-03-02', '4'],
			['1', '2024-03-01', '3'],
			['4', '2024-03-01', '2'],
			['3', '2024-03-04', '1']
		]);
	});

	it('describe the tables for the schema pane and autocomplete', () => {
		const p = report.problems.find((x) => x.meta.slug === 'top-two-products-per-category')!;
		expect(p.tables.map((t) => t.name)).toEqual(['products', 'order_items']);
		expect(p.tables[0].columns).toContainEqual({ name: 'list_price', type: 'numeric(10,2)' });
		expect(p.tables[0].columns[0]).toEqual({ name: 'product_id', type: 'integer', pk: true });
		// Composite primary key, and a foreign key.
		expect(p.tables[1].columns.slice(0, 2)).toEqual([
			{ name: 'order_id', type: 'integer', pk: true },
			{ name: 'product_id', type: 'integer', pk: true, ref: 'products.product_id' }
		]);
	});

	it('ship the sample input per table, in insertion order, as text', () => {
		const p = report.problems.find((x) => x.meta.slug === 'top-two-products-per-category')!;
		expect(p.sampleTables.map((t) => t.name)).toEqual(['products', 'order_items']);
		const products = p.sampleTables[0].data;
		expect(products.columns.map((c) => c.name)).toEqual(['product_id', 'name', 'category', 'list_price']);
		expect(products.rows[0]).toEqual(['100', 'Cast-iron skillet', 'kitchen', '45.00']);
		for (const s of report.problems) expect(s.sampleTables.every((t) => t.data.rows.length > 0), s.meta.slug).toBe(true);
	});

	it('ship alt solutions with their leading comment as a note', () => {
		const p = report.problems.find((x) => x.meta.slug === 'top-two-products-per-category')!;
		expect(p.alternatives.length).toBeGreaterThan(0);
		for (const a of p.alternatives) {
			expect(a.note).not.toBe('');
			expect(a.sql).not.toMatch(/^--/);
		}
	});

	it('catch every trap with a test other than the sample', () => {
		for (const s of report.summaries) {
			for (const c of s.catches) {
				expect(c.tests.filter((t) => !t.startsWith('01-')), `${s.folder}/${c.trap}`).not.toEqual([]);
			}
		}
	});
});

describe('broken fixtures', () => {
	let report: BuildReport;
	beforeAll(async () => {
		report = await buildProblems({ problemsDir: 'tools/fixtures/broken', outDir: null });
	});

	it('build nothing', () => {
		expect(report.problems).toEqual([]);
	});

	it('fail a trap that passes every test, a trap that only errors, and a wrong alt', () => {
		expect(messagesFor(report, 'tools/fixtures/broken/0901-trap-passes/')).toEqual([
			expect.stringMatching(/^alt\/distinct-amounts\.sql: fails .*03-repeat-amount\.sql \("Repeat amount"\): Right number of rows/),
			'traps/count-pk.sql: passes every test. Add a test that this wrong answer fails (CONTENT §3).',
			expect.stringMatching(/^traps\/typo\.sql: errors on the sample .*syntax error at or near "SELEC"/)
		]);
	});

	it('fail a reference whose order depends on row order, and too few tests', () => {
		expect(messagesFor(report, 'tools/fixtures/broken/0902-ambiguous-order/')).toEqual([
			'tests: has 2 tests; a medium problem needs at least 7 (CONTENT §3)',
			expect.stringMatching(/^solution\.sql: gives a different answer when the rows of .*01-sample\.sql are inserted in reverse order \(Row 2, column order_id: expected "2", got "3"\)\. The result depends on row order/)
		]);
	});

	it('fail invalid front matter and files', () => {
		expect(messagesFor(report, 'tools/fixtures/broken/0903-bad-front-matter/')).toEqual([
			'problem.md: slug "wrong-slug" doesn\'t match the folder name "bad-front-matter"',
			'problem.md: unknown category "window-funcs" (see problems/_taxonomy.yaml)',
			'explanation.md: missing (every problem needs problem.md, schema.sql, tests/, solution.sql, explanation.md)',
			'tests/01-sample.sql: must start with "-- name: …" and "-- checks: …" comment lines'
		]);
	});

	it('fail a correct answer that is too slow for the browser', async () => {
		// A limit no query can meet stands in for a slow query, so the test doesn't depend on timing.
		const slow = await buildProblems({ problemsDir: 'tools/fixtures/broken', outDir: null, maxQueryMs: -1 });
		const msgs = messagesFor(slow, 'tools/fixtures/broken/0901-trap-passes/');
		expect(msgs.some((m) => /^solution\.sql: takes \d+ ms on .*keep every correct answer under -1 ms/.test(m))).toBe(true);
	});

	it('fail an empty sample and tests that cannot tell answers apart', () => {
		expect(messagesFor(report, 'tools/fixtures/broken/0904-identical-tests/')).toEqual([
			'tests/01-sample.sql: the sample must have a non-empty expected output (or set sample_may_be_empty: true)',
			'tests: every test has the same expected output, so the tests cannot tell answers apart'
		]);
	});
});

describe('splitNote', () => {
	it('takes every leading comment line as the note', () => {
		expect(splitNote('-- One way.\n--  Two lines.\nSELECT 1;\n-- trailing\n')).toEqual({
			note: 'One way. Two lines.',
			sql: 'SELECT 1;\n-- trailing\n'
		});
	});
	it('gives an empty note without a comment', () => {
		expect(splitNote('\nSELECT 1;')).toEqual({ note: '', sql: 'SELECT 1;\n' });
	});
});

describe('markdown', () => {
	it('colours sql code blocks, escaping their text, and leaves other blocks alone', () => {
		const html = markdown("```sql\nSELECT '<b>' FROM t;\n```\n\n```\nplain <i>\n```\n");
		expect(html).toContain('<span class="syn-k">SELECT</span>');
		expect(html).toContain('&lt;b&gt;');
		expect(html).not.toContain("'<b>'");
		expect(html).toContain('<pre><code>plain &lt;i&gt;');
	});
});

describe('study plans', () => {
	const plan = (slug: string, problems: string[]) => ({
		slug,
		title: 'A plan',
		blurb: 'Some words.',
		sections: [{ title: null, problems }]
	});

	it('every plan in problems/_plans.yaml names real problems, each once', () => {
		const issues: Issue[] = [];
		const slugs = new Set(readdirSync('problems').filter((n) => /^\d{4}-/.test(n)).map((n) => n.slice(5)));
		const plans = loadPlans('problems/_plans.yaml', slugs, issues);
		expect(issues).toEqual([]);
		expect(plans.length).toBeGreaterThanOrEqual(4);
		for (const p of plans) expect(p.sections.flatMap((s) => s.problems).length).toBeGreaterThan(0);
	});

	it('rejects unknown problems, repeats within a plan and duplicate plan slugs', () => {
		const issues: Issue[] = [];
		checkPlans([plan('a', ['x', 'y', 'x']), plan('b', ['z']), plan('a', ['x'])], new Set(['x', 'y']), 'plans.yaml', issues);
		expect(issues.map((i) => i.message)).toEqual([
			'plan "a": "x" is listed twice',
			'plan "b": no problem "z"',
			'plan "a" is defined twice'
		]);
	});

	it('a missing plans file means no plans', () => {
		const issues: Issue[] = [];
		expect(loadPlans('no/such/_plans.yaml', new Set(), issues)).toEqual([]);
		expect(issues).toEqual([]);
	});
});

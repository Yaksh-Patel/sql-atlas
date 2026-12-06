import { describe, expect, it } from 'vitest';
import { readFileSync, readdirSync } from 'node:fs';
import { MAX_TEST_INPUT } from './progress/merge';
import { MAX_INPUT, checkTestInput, exampleInput, testInput } from './custom-test';

const TABLES = ['orders', 'customers'];
const ok = (src: string) => checkTestInput(src, TABLES);
const fail = (src: string) => {
	const r = checkTestInput(src, TABLES);
	if (r.ok) throw new Error(`expected a rejection: ${src}`);
	return r;
};

describe('checkTestInput: accepted', () => {
	it('takes plain INSERT … VALUES into the problem tables and counts rows', () => {
		expect(
			ok(`INSERT INTO orders VALUES
    (1000, 1, 'delivered', 'card', 120.00, '2024-03-01 09:15:00'),
    (1001, 2, 'it''s', NULL, -45.5, '2024-03-01');
INSERT INTO customers (customer_id, name) VALUES (1, 'Ana');`)
		).toEqual({ ok: true, rows: 3 });
	});

	it('takes nothing at all (every table empty), comments and stray semicolons', () => {
		expect(ok('')).toEqual({ ok: true, rows: 0 });
		expect(ok('-- nothing\n/* still /* nothing */ */ ;;')).toEqual({ ok: true, rows: 0 });
	});

	it('takes casts, typed literals, booleans, DEFAULT, exponents and E-strings', () => {
		expect(
			ok(`insert into "orders" ("order_id", status) values
  ('2024-03-01'::date, DATE '2024-03-02', TIMESTAMP WITH TIME ZONE '2024-03-01 10:00+00',
   '5'::numeric(10, 2), TRUE, false, DEFAULT, 1.5e3, .5, +2, E'a\\'b', INTERVAL '1 day', '{}'::text[],
   '{"plan": "pro", "items": [1, 2]}'::jsonb, JSONB '{"a": null}')`)
		).toEqual({ ok: true, rows: 1 });
	});

	it('matches unquoted table names in any case', () => {
		expect(ok('INSERT INTO Orders VALUES (1)').ok).toBe(true);
	});
});

describe('checkTestInput: rejected', () => {
	it('anything that is not an INSERT', () => {
		for (const s of ['UPDATE orders SET x = 1', 'DROP TABLE orders', 'SELECT 1', 'COPY orders FROM stdin']) {
			expect(fail(s).message).toMatch(/Only INSERT INTO … VALUES/);
		}
		expect(fail('INSERT INTO orders VALUES (1);\nDELETE FROM orders')).toMatchObject({ line: 2, column: 1 });
	});

	it('tables outside the problem, and schema-qualified names', () => {
		expect(fail('INSERT INTO pg_class VALUES (1)').message).toMatch(/isn't one of this problem's tables \(orders, customers\)/);
		expect(fail('INSERT INTO t1.orders VALUES (1)').message).toMatch(/without a schema/);
		expect(fail('INSERT INTO public.orders VALUES (1)').message).toMatch(/without a schema/);
		// A quoted name is exact.
		expect(fail('INSERT INTO "Orders" VALUES (1)').message).toMatch(/isn't one of/);
	});

	it('INSERT … SELECT, DEFAULT VALUES, ON CONFLICT and RETURNING', () => {
		expect(fail('INSERT INTO orders SELECT * FROM t1.orders').message).toMatch(/Expected VALUES/);
		expect(fail('INSERT INTO orders DEFAULT VALUES').message).toMatch(/Expected VALUES/);
		expect(fail('INSERT INTO orders VALUES (1) ON CONFLICT DO NOTHING').message).toMatch(/ON CONFLICT/);
		expect(fail('INSERT INTO orders VALUES (1) RETURNING *').message).toMatch(/RETURNING/);
	});

	it('function calls, subqueries and expressions in values', () => {
		expect(fail('INSERT INTO orders VALUES (pg_sleep(10))').message).toMatch(/isn't a plain value/);
		expect(fail('INSERT INTO orders VALUES (now())').message).toMatch(/isn't a plain value/);
		expect(fail('INSERT INTO orders VALUES ((SELECT max(order_id) FROM t3.orders))').message).toMatch(/subquery/);
		expect(fail('INSERT INTO orders VALUES (1 + 2)').message).toMatch(/Expected a comma or the closing/);
		expect(fail("INSERT INTO orders VALUES (date('2024-01-01'))").message).toMatch(/Function calls|plain value|quoted/);
		expect(fail('INSERT INTO orders VALUES ($1)').message).toMatch(/"\$" isn't a plain value/);
		expect(fail('INSERT INTO orders VALUES ($$x$$)').ok).toBe(false);
	});

	it('unclosed strings, quoted names and comments, with where they start', () => {
		expect(fail("INSERT INTO orders VALUES\n  (1, 'oops)")).toMatchObject({ line: 2, column: 7 });
		expect(fail('INSERT INTO "orders VALUES (1)').message).toMatch(/quoted name is never closed/);
		expect(fail('/* open').message).toMatch(/comment is never closed/);
	});

	it('a missing semicolon between statements, and input that is too long', () => {
		expect(fail('INSERT INTO orders VALUES (1)\nINSERT INTO orders VALUES (2)')).toMatchObject({ line: 2 });
		expect(fail('-'.repeat(MAX_INPUT + 1)).message).toMatch(/at most 512 KB/);
		expect(MAX_INPUT).toBe(MAX_TEST_INPUT);
	});
});

describe('exampleInput', () => {
	const tables = [
		{ name: 'orders', columns: [{ name: 'order_id' }, { name: 'status' }] },
		{ name: 'refunds', columns: [{ name: 'refund_id' }, { name: 'order_id' }] }
	];
	it('drops the test header, keeps the rows, and templates empty tables', () => {
		const text = exampleInput(
			"-- name: Sample\n-- checks: The example.\nINSERT INTO orders VALUES\n    (1, 'x');\n",
			tables
		);
		expect(text).not.toMatch(/name: Sample|checks:/);
		expect(text).toContain("INSERT INTO orders VALUES\n    (1, 'x');");
		expect(text).toContain('-- INSERT INTO refunds (refund_id, order_id) VALUES');
		expect(checkTestInput(text, ['orders', 'refunds'])).toEqual({ ok: true, rows: 1 });
	});
});

describe('testInput (Copy to custom test)', () => {
	it('names the test it came from and drops the header', () => {
		const text = testInput("-- name: Ties\n-- checks: Ties at second place.\nINSERT INTO orders VALUES (1);", 3, 'Ties');
		expect(text).toBe('-- Copied from test 3 (Ties). Change these rows, then Run.\n\nINSERT INTO orders VALUES (1);\n');
	});

	// Every test of every problem must copy into a custom test that the checker accepts, the
	// large generated ones included (needs `npm run build:problems`, which CI runs first).
	it('accepts a copy of every compiled test, quickly', () => {
		const dir = 'static/data/problems';
		let n = 0;
		const t0 = performance.now();
		for (const f of readdirSync(dir)) {
			const p = JSON.parse(readFileSync(`${dir}/${f}`, 'utf8'));
			const tables = p.tables.map((t: { name: string }) => t.name);
			p.tests.forEach((t: { setupSql: string; name: string }, i: number) => {
				const r = checkTestInput(testInput(t.setupSql, i + 1, t.name), tables);
				expect(r, `${f} test ${i + 1}`).toMatchObject({ ok: true });
				n++;
			});
		}
		expect(n).toBeGreaterThan(300);
		expect(performance.now() - t0).toBeLessThan(5000);
	});
});

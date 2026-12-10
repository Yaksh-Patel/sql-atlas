import { PGlite } from '@electric-sql/pglite';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { checkInSchema, loadSchema, openSession, QueryError, runInSchema, START_PARAMS, type Session } from '../engine/session';
import { closest, codeParts, editDistance, explainError, RULES, SAMPLE_SCHEMA, tokenize } from './explain';

const TABLES = [
	{ name: 'customers', columns: ['id', 'name', 'city'].map((name) => ({ name })) },
	{
		name: 'orders',
		columns: ['id', 'customer_id', 'amount', 'status', 'placed_at', 'order_date'].map((name) => ({ name }))
	}
];

async function errorOf(p: Promise<unknown>): Promise<QueryError> {
	try {
		await p;
	} catch (e) {
		if (e instanceof QueryError) return e;
		throw e;
	}
	throw new Error('no error');
}

describe('every catalogue entry matches the error its samples really raise', () => {
	let s: Session;
	beforeAll(async () => {
		s = await openSession(new PGlite({ startParams: START_PARAMS }));
		await loadSchema(s, 't0', SAMPLE_SCHEMA);
	});
	afterAll(() => s.db.close());

	const cases = RULES.flatMap((r) => r.samples.map((sql) => [r.id, sql] as const));
	it.each(cases)('%s: %s', async (id, sql) => {
		const e = await errorOf(runInSchema(s, 't0', sql));
		const help = explainError(e, { sql, tables: TABLES });
		expect(help?.id, `${e.code} ${e.message}`).toBe(id);
		expect(help!.meaning.length).toBeGreaterThan(10);
		expect(help!.fix.length).toBeGreaterThan(5);
		// Backticks pair up, so every code span closes.
		expect((help!.meaning.match(/`/g) ?? []).length % 2).toBe(0);
		expect((help!.fix.match(/`/g) ?? []).length % 2).toBe(0);
		// The check as you type (parse + describe) gets the same help when it sees the error.
		const checked = await checkInSchema(s, 't0', sql).then(
			() => null,
			(err: QueryError) => err
		);
		if (checked) expect(explainError(checked, { sql, tables: TABLES })?.id).toBe(id);
	});

	it('every rule has a sample', () => {
		for (const r of RULES) expect(r.samples.length, r.id).toBeGreaterThan(0);
	});
});

describe('explainError fills in names', () => {
	const run = (message: string, code: string, sql = '', position: number | null = null) =>
		explainError({ message, code, position }, { sql, tables: TABLES });

	it('GROUP BY names the column, with and without a GROUP BY', () => {
		const msg = 'column "orders.amount" must appear in the GROUP BY clause or be used in an aggregate function';
		expect(run(msg, '42803', 'SELECT customer_id, amount FROM orders GROUP BY 1')?.fix).toBe(
			'Add `amount` to GROUP BY, or wrap it in an aggregate such as `MAX(amount)` or `SUM(amount)`.'
		);
		expect(run(msg, '42803', 'SELECT amount, COUNT(*) FROM orders')?.fix).toContain('`GROUP BY amount`');
	});

	it('unknown column: did you mean, from the schema', () => {
		expect(run('column "amout" does not exist', '42703', 'SELECT amout FROM orders')?.fix).toBe('Did you mean `amount`?');
		expect(run('column "ordr_date" does not exist', '42703', 'SELECT ordr_date FROM orders')?.fix).toBe('Did you mean `order_date`?');
		expect(run('column "name" does not exist', '42703', 'SELECT name FROM orders')?.meaning).toContain('`customers`');
	});

	it('unknown table lists the tables when nothing is close', () => {
		expect(run('relation "payments" does not exist', '42P01', 'SELECT * FROM payments')?.fix).toBe(
			"This problem's tables are `customers` and `orders`."
		);
		expect(run('relation "ordrs" does not exist', '42P01')?.fix).toBe('Did you mean `orders`?');
	});

	it('a CTE name counts as a table for did-you-mean', () => {
		const sql = 'WITH totals AS (SELECT 1) SELECT * FROM totls';
		expect(run('relation "totls" does not exist', '42P01', sql)?.fix).toBe('Did you mean `totals`?');
	});

	it('ambiguous column names the tables that have it', () => {
		const sql = 'SELECT id FROM orders JOIN customers ON customers.id = orders.customer_id';
		expect(run('column reference "id" is ambiguous', '42702', sql)?.fix).toContain('`customers.id` or `orders.id`');
	});

	it('LIMIT a, b becomes LIMIT b OFFSET a', () => {
		expect(run('LIMIT #,# syntax is not supported', '42601', 'SELECT 1 LIMIT 10, 5')?.fix).toBe('Write `LIMIT 5 OFFSET 10`.');
	});

	it('nothing for an unknown code, or without a code', () => {
		expect(run('something odd', '99999')).toBeNull();
		expect(explainError({ message: 'division by zero', code: null })).toBeNull();
	});

	it('works without a schema or SQL', () => {
		expect(explainError({ message: 'relation "x" does not exist', code: '42P01' })?.fix).toBe(
			'Check the spelling against the Tables tab.'
		);
		expect(explainError({ message: 'syntax error at end of input', code: '42601' })?.id).toBe('end-of-input');
	});
});

describe('helpers', () => {
	it('editDistance counts a swap of neighbours as one edit', () => {
		expect(editDistance('FORM', 'FROM')).toBe(1);
		expect(editDistance('amout', 'amount')).toBe(1);
		expect(editDistance('abc', 'abc')).toBe(0);
	});

	it('closest ignores short words and exact matches', () => {
		expect(closest('ab', ['abc'])).toBeNull();
		expect(closest('id', ['id'])).toBeNull();
		expect(closest('custmer_id', ['customer_id', 'id'])).toBe('customer_id');
	});

	it('tokenize skips comments and strings, and tracks bracket depth', () => {
		const t = tokenize("SELECT 'a ( b', x -- (\nFROM (y)");
		expect(t.map((k) => k.text)).toEqual(['SELECT', "'a ( b'", ',', 'x', 'FROM', '(', 'y', ')']);
		expect(t.find((k) => k.text === 'y')?.depth).toBe(1);
	});

	it('codeParts splits on backticks', () => {
		expect(codeParts('Add `x` to GROUP BY')).toEqual([
			{ code: false, text: 'Add ' },
			{ code: true, text: 'x' },
			{ code: false, text: ' to GROUP BY' }
		]);
	});
});

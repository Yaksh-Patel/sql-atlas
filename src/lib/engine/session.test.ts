import { PGlite } from '@electric-sql/pglite';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { checkInSchema, checkQueryShape, queryStart, loadCustomSchema, loadSchema, openSession, QueryError, runInSchema, START_PARAMS, type Session } from './session';

describe('checkQueryShape', () => {
	it.each([
		['SELECT 1', null],
		['  with x as (select 1) select * from x', null],
		['-- note\n/* a /* nested */ comment */\nselect 1', null],
		['VALUES (1)', null],
		['TABLE orders', null],
		['(SELECT 1) UNION (SELECT 2)', null],
		['', 'Write a query first.'],
		['-- just a comment', 'Write a query first.'],
		[' ; ', 'Write a query first.'],
		['DELETE FROM orders', 'Only SELECT queries are graded. Start with SELECT or WITH.'],
		['selectx 1', 'Only SELECT queries are graded. Start with SELECT or WITH.']
	])('%j → %j', (sql, out) => expect(checkQueryShape(sql)).toBe(out));
});

describe('queryStart', () => {
	it.each([
		['SELECT 1', 1],
		['  \n  DELETE FROM t', 6],
		['-- note\nSELEC 1', 9],
		['/* a /* b */ c */ TABLE t', 19]
	])('%j → %i', (sql, at) => expect(queryStart(sql)).toBe(at));
});

describe('runInSchema (the browser engine rules)', () => {
	let s: Session;
	beforeAll(async () => {
		s = await openSession(new PGlite({ startParams: START_PARAMS }));
		await loadSchema(
			s,
			't0',
			'CREATE TABLE orders (id int PRIMARY KEY, amount numeric(10,2), at timestamp, atz timestamptz, ok boolean);',
			"INSERT INTO orders VALUES (1, 10.50, '2024-02-29 23:30:00', '2024-02-29 23:30:00+05:30', true), (2, NULL, NULL, NULL, false);"
		);
	});
	afterAll(() => s.db.close());

	it('returns every value as Postgres text, timestamps in UTC', async () => {
		const r = await runInSchema(s, 't0', 'SELECT id, amount, at, atz, ok, 1.0::float8 / 3 AS f FROM orders ORDER BY id');
		expect(r.rows).toEqual([
			['1', '10.50', '2024-02-29 23:30:00', '2024-02-29 18:00:00+00', 't', '0.3333333333333333'],
			['2', null, null, null, 'f', '0.3333333333333333']
		]);
		expect(r.columns.map((c) => c.type)).toEqual([23, 1700, 1114, 1184, 16, 701]);
	});

	it('accepts a trailing semicolon and trailing comment', async () => {
		expect((await runInSchema(s, 't0', 'SELECT 1 AS x; -- done')).rows).toEqual([['1']]);
	});

	it('rejects writes and leaves the data intact', async () => {
		for (const sql of ['DELETE FROM orders', 'WITH d AS (DELETE FROM orders RETURNING *) SELECT * FROM d', 'DROP TABLE orders']) {
			await expect(runInSchema(s, 't0', sql)).rejects.toBeInstanceOf(QueryError);
		}
		expect((await runInSchema(s, 't0', 'SELECT count(*) FROM orders')).rows).toEqual([['2']]);
	});

	it('rejects a second statement with a plain message', async () => {
		await expect(runInSchema(s, 't0', 'SELECT 1; SELECT 2')).rejects.toThrow('Only one statement is graded.');
	});

	it('reports error positions relative to the user query', async () => {
		const err = await runInSchema(s, 't0', 'SELECT amount\nFROM orderz').catch((e) => e);
		expect(err).toBeInstanceOf(QueryError);
		expect(err.message).toBe('relation "orderz" does not exist');
		expect(err.position).toBe('SELECT amount\nFROM '.length + 1);
	});

	it('only sees the test schema', async () => {
		await expect(runInSchema(s, 't0', 'SELECT * FROM pg_catalog.pg_class LIMIT 1')).resolves.toBeTruthy();
		await expect(runInSchema(s, 't0', 'SELECT * FROM public.orders')).rejects.toThrow('does not exist');
	});

	it('reads at most 10,001 rows from a huge result', async () => {
		const r = await runInSchema(s, 't0', 'SELECT g FROM generate_series(1, 5000000) g');
		expect(r.rows.length).toBe(10_001);
	});

	describe('loadCustomSchema', () => {
		const SCHEMA =
			'CREATE TABLE customers (id int PRIMARY KEY); CREATE TABLE orders (id int PRIMARY KEY, customer_id int REFERENCES customers (id), at date);';

		it('loads the rows, and queries run on them like on any test', async () => {
			await loadCustomSchema(s, 'tcustom', SCHEMA, "INSERT INTO customers VALUES (1);\nINSERT INTO orders VALUES (10, 1, '2024-03-01');");
			expect((await runInSchema(s, 'tcustom', 'SELECT id, at FROM orders')).rows).toEqual([['10', '2024-03-01']]);
		});

		it('reports a bad value with its position in the input, and keeps no partial rows', async () => {
			const input = "INSERT INTO customers VALUES (1);\nINSERT INTO orders VALUES (10, 1, '2024-02-30');";
			const err = await loadCustomSchema(s, 'tcustom', SCHEMA, input).catch((e) => e);
			expect(err).toBeInstanceOf(QueryError);
			expect(err.message).toMatch(/date\/time field value out of range/);
			expect(err.position).toBe(input.indexOf("'2024-02-30'") + 1);
			expect((await runInSchema(s, 'tcustom', 'SELECT count(*) FROM customers')).rows).toEqual([['0']]);
			// The session is usable afterwards, back on the public search path.
			expect((await runInSchema(s, 't0', 'SELECT count(*) FROM orders')).rows).toEqual([['2']]);
		});

		it('lets Postgres enforce the schema (a missing foreign key)', async () => {
			const err = await loadCustomSchema(s, 'tcustom', SCHEMA, 'INSERT INTO orders VALUES (10, 7, NULL);').catch((e) => e);
			expect(err).toBeInstanceOf(QueryError);
			expect(err.message).toMatch(/foreign key/);
		});
	});
});

describe('checkInSchema (check as you type: parse and analyse, never run)', () => {
	let s: Session;
	beforeAll(async () => {
		s = await openSession(new PGlite({ startParams: START_PARAMS }));
		await loadSchema(s, 't0', 'CREATE TABLE orders (id int PRIMARY KEY, amount numeric(10,2));', 'INSERT INTO orders VALUES (1, 2.50);');
	});
	afterAll(() => s.db.close());

	const problem = async (sql: string) => {
		try {
			await checkInSchema(s, 't0', sql);
			return null;
		} catch (e) {
			expect(e).toBeInstanceOf(QueryError);
			const q = e as QueryError;
			return { message: q.message, position: q.position };
		}
	};

	it('passes a good query, a trailing semicolon included', async () => {
		expect(await problem('SELECT id, amount FROM orders ORDER BY id')).toBeNull();
		expect(await problem('SELECT 1;')).toBeNull();
	});

	it('reports syntax errors and unknown names at their position in the user text', async () => {
		expect(await problem('SELEC 1')).toEqual({ message: 'syntax error at or near "SELEC"', position: 1 });
		expect(await problem('SELECT nope FROM orders')).toEqual({ message: 'column "nope" does not exist', position: 8 });
		expect(await problem('SELECT * FROM nope')).toMatchObject({ position: 15 });
		expect(await problem('SELECT * FROM orders WHERE (')).toMatchObject({ position: 29 });
	});

	it('never executes: a sleep and an endless recursion return at once', async () => {
		const t0 = performance.now();
		expect(await problem('SELECT pg_sleep(5)')).toBeNull();
		expect(await problem('WITH RECURSIVE r(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM r) SELECT * FROM r')).toBeNull();
		expect(performance.now() - t0).toBeLessThan(1000);
	});

	it('leaves no transaction open, and the tests still run after a failed check', async () => {
		await problem('SELEC 1');
		const r = await runInSchema(s, 't0', 'SELECT amount FROM orders');
		expect(r.rows).toEqual([['2.50']]);
	});

	it('gives no position for two statements', async () => {
		expect(await problem('SELECT 1; SELECT 2')).toMatchObject({ position: null });
	});
});


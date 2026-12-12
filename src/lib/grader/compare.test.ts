import { describe, expect, it } from 'vitest';
import { canonicalDecimal, compare, DIFF_LIMIT, type CompareOptions } from './compare';
import type { Cell, ResultSet } from '../engine/session';

const INT4 = 23, INT8 = 20, NUMERIC = 1700, FLOAT8 = 701, FLOAT4 = 700, TEXT = 25, BOOL = 16,
	DATE = 1082, TIMESTAMP = 1114;

const UNORDERED: CompareOptions = { ordered: false, compareColumnNames: false };
const ORDERED: CompareOptions = { ordered: true, compareColumnNames: false };

/** rs(['id', INT4], ['name', TEXT])(['1', 'a'], ['2', null]) */
const rs =
	(...cols: [string, number][]) =>
	(...rows: Cell[][]): ResultSet => ({
		columns: cols.map(([name, type]) => ({ name, type })),
		rows
	});

describe('canonicalDecimal', () => {
	it.each([
		['2', '2'], ['2.0', '2'], ['2.000', '2'], ['002.50', '2.5'], ['-0.00', '0'], ['0', '0'],
		['-12.340', '-12.34'], ['.5', '0.5'], ['+3', '3'], ['NaN', 'NaN'], ['Infinity', 'Infinity'],
		['-Infinity', '-Infinity'], ['12345678901234567890.10', '12345678901234567890.1']
	])('%s → %s', (input, out) => expect(canonicalDecimal(input)).toBe(out));
});

describe('columns', () => {
	const exp = rs(['a', INT4], ['b', TEXT])(['1', 'x']);

	it('fails on a different column count', () => {
		const r = compare(rs(['a', INT4])(['1']), exp, UNORDERED);
		expect(r).toMatchObject({ pass: false, reason: { kind: 'column-count', expected: 2, got: 1 } });
		expect(r.pass || r.message).toBe('Expected 2 columns, got 1.');
	});

	it('ignores column names by default', () => {
		expect(compare(rs(['x', INT4], ['y', TEXT])(['1', 'x']), exp, UNORDERED).pass).toBe(true);
	});

	it('checks names case-insensitively when asked', () => {
		const opts = { ...UNORDERED, compareColumnNames: true };
		expect(compare(rs(['A', INT4], ['B', TEXT])(['1', 'x']), exp, opts).pass).toBe(true);
		expect(compare(rs(['a', INT4], ['c', TEXT])(['1', 'x']), exp, opts)).toMatchObject({
			pass: false,
			reason: { kind: 'column-names', expected: ['a', 'b'], got: ['a', 'c'] }
		});
	});

	it('checks the column count even when both results are empty', () => {
		expect(compare(rs(['a', INT4])(), rs(['a', INT4], ['b', INT4])(), UNORDERED).pass).toBe(false);
		expect(compare(rs(['a', INT4])(), rs(['a', INT4])(), UNORDERED).pass).toBe(true);
	});
});

describe('numbers', () => {
	it('compares integers and numerics as exact decimals across types', () => {
		const exp = rs(['n', INT4])(['2']);
		for (const [v, t] of [['2', INT8], ['2.0', NUMERIC], ['2.000', NUMERIC]] as const) {
			expect(compare(rs(['n', t])([v]), exp, UNORDERED).pass).toBe(true);
		}
		expect(compare(rs(['n', NUMERIC])(['2.01']), exp, UNORDERED).pass).toBe(false);
	});

	it('keeps numeric exact without a tolerance: rounding to 2 places matters', () => {
		const exp = rs(['avg', NUMERIC])(['3.33']);
		expect(compare(rs(['avg', NUMERIC])(['3.3333333333333333']), exp, UNORDERED).pass).toBe(false);
		expect(compare(rs(['avg', NUMERIC])(['3.330']), exp, UNORDERED).pass).toBe(true);
	});

	it('compares big integers without losing precision', () => {
		const exp = rs(['n', INT8])(['9007199254740993']);
		expect(compare(rs(['n', INT8])(['9007199254740992']), exp, UNORDERED).pass).toBe(false);
		expect(compare(rs(['n', NUMERIC])(['9007199254740993.00']), exp, UNORDERED).pass).toBe(true);
	});

	it('compares floats within the default tolerance', () => {
		const exp = rs(['r', FLOAT8])(['0.3333333333333333']);
		expect(compare(rs(['r', FLOAT8])(['0.33333333333333326']), exp, UNORDERED).pass).toBe(true);
		expect(compare(rs(['r', NUMERIC])(['0.333333333333']), exp, UNORDERED).pass).toBe(true);
		expect(compare(rs(['r', FLOAT8])(['0.3334']), exp, UNORDERED).pass).toBe(false);
		expect(compare(rs(['r', FLOAT4])(['0.33333334']), exp, UNORDERED).pass).toBe(true);
	});

	it('uses a relative tolerance for large floats and an absolute one near zero', () => {
		const opts = { ...UNORDERED, floatTolerance: 1e-6 };
		expect(compare(rs(['x', FLOAT8])(['1000000.5']), rs(['x', FLOAT8])(['1000000.4']), opts).pass).toBe(true);
		expect(compare(rs(['x', FLOAT8])(['0.0000005']), rs(['x', FLOAT8])(['0']), opts).pass).toBe(true);
		expect(compare(rs(['x', FLOAT8])(['0.000002']), rs(['x', FLOAT8])(['0']), opts).pass).toBe(false);
	});

	it('applies a problem tolerance to numeric columns too', () => {
		const exp = rs(['avg', NUMERIC])(['3.3333333333333333']);
		const got = rs(['avg', NUMERIC])(['3.33333333']);
		expect(compare(got, exp, UNORDERED).pass).toBe(false);
		expect(compare(got, exp, { ...UNORDERED, floatTolerance: 1e-6 }).pass).toBe(true);
	});

	it('handles NaN and infinities', () => {
		for (const v of ['NaN', 'Infinity', '-Infinity']) {
			expect(compare(rs(['x', FLOAT8])([v]), rs(['x', FLOAT8])([v]), UNORDERED).pass).toBe(true);
			expect(compare(rs(['x', NUMERIC])([v]), rs(['x', NUMERIC])([v]), UNORDERED).pass).toBe(true);
		}
		expect(compare(rs(['x', FLOAT8])(['NaN']), rs(['x', FLOAT8])(['0']), UNORDERED).pass).toBe(false);
		expect(compare(rs(['x', FLOAT8])(['Infinity']), rs(['x', FLOAT8])(['-Infinity']), UNORDERED).pass).toBe(false);
	});

	it('compares a number against a text column as text', () => {
		const exp = rs(['n', INT4])(['2']);
		expect(compare(rs(['n', TEXT])(['2']), exp, UNORDERED).pass).toBe(true);
		expect(compare(rs(['n', TEXT])(['2.0']), exp, UNORDERED).pass).toBe(false);
	});
});

describe('text and other types', () => {
	it('is exact: case and whitespace count', () => {
		const exp = rs(['s', TEXT])(['Card']);
		expect(compare(rs(['s', TEXT])(['card']), exp, UNORDERED).pass).toBe(false);
		expect(compare(rs(['s', TEXT])(['Card ']), exp, UNORDERED).pass).toBe(false);
		expect(compare(rs(['s', TEXT])(['Card']), exp, UNORDERED).pass).toBe(true);
	});

	it('compares booleans, dates and timestamps as Postgres text', () => {
		const exp = rs(['b', BOOL], ['d', DATE], ['ts', TIMESTAMP])(['t', '2024-02-29', '2024-02-29 23:59:59']);
		expect(compare(rs(['b', BOOL], ['d', DATE], ['ts', TIMESTAMP])(['t', '2024-02-29', '2024-02-29 23:59:59']), exp, UNORDERED).pass).toBe(true);
		expect(compare(rs(['b', BOOL], ['d', DATE], ['ts', TIMESTAMP])(['f', '2024-02-29', '2024-02-29 23:59:59']), exp, UNORDERED).pass).toBe(false);
		// A date is not the same answer as midnight on that date.
		expect(compare(rs(['b', BOOL], ['d', TIMESTAMP], ['ts', TIMESTAMP])(['t', '2024-02-29 00:00:00', '2024-02-29 23:59:59']), exp, UNORDERED).pass).toBe(false);
	});
});

describe('NULLs', () => {
	it('NULL equals NULL and nothing else', () => {
		const exp = rs(['a', TEXT], ['n', INT4], ['f', FLOAT8])([null, null, null]);
		expect(compare(rs(['a', TEXT], ['n', INT4], ['f', FLOAT8])([null, null, null]), exp, UNORDERED).pass).toBe(true);
		expect(compare(rs(['a', TEXT], ['n', INT4], ['f', FLOAT8])(['', null, null]), exp, UNORDERED).pass).toBe(false);
		expect(compare(rs(['a', TEXT], ['n', INT4], ['f', FLOAT8])([null, '0', null]), exp, UNORDERED).pass).toBe(false);
		expect(compare(rs(['a', TEXT], ['n', INT4], ['f', FLOAT8])([null, null, '0']), exp, UNORDERED).pass).toBe(false);
		expect(compare(rs(['a', TEXT], ['n', INT4], ['f', FLOAT8])([null, null, 'NaN']), exp, UNORDERED).pass).toBe(false);
	});

	it('does not confuse the text "NULL" with NULL', () => {
		expect(compare(rs(['a', TEXT])(['NULL']), rs(['a', TEXT])([null]), UNORDERED).pass).toBe(false);
	});
});

describe('unordered rows (multiset)', () => {
	const exp = rs(['k', TEXT], ['n', INT4])(['a', '1'], ['b', '2'], ['b', '2'], ['c', '3']);

	it('ignores row order', () => {
		expect(compare(rs(['k', TEXT], ['n', INT4])(['c', '3'], ['b', '2.0'], ['a', '1'], ['b', '2']), exp, UNORDERED).pass).toBe(true);
	});

	it('counts duplicates', () => {
		const r = compare(rs(['k', TEXT], ['n', INT4])(['a', '1'], ['b', '2'], ['c', '3'], ['c', '3']), exp, UNORDERED);
		expect(r).toMatchObject({ pass: false, reason: { kind: 'rows-differ', missing: 1, extra: 1 } });
		expect(!r.pass && r.diff).toEqual({
			missing: [['b', '2']],
			extra: [['c', '3']],
			missingRows: [2],
			extraRows: [3],
			truncated: false
		});
	});

	it('reports the row count first, with the diff', () => {
		const r = compare(rs(['k', TEXT], ['n', INT4])(['a', '1'], ['b', '2'], ['c', '3']), exp, UNORDERED);
		expect(r).toMatchObject({ pass: false, reason: { kind: 'row-count', expected: 4, got: 3 } });
		expect(!r.pass && r.message).toBe('Expected 4 rows, got 3.');
		expect(!r.pass && r.diff).toEqual({
			missing: [['b', '2']],
			extra: [],
			missingRows: [2],
			extraRows: [],
			truncated: false
		});
	});

	it('reports missing rows in their original order', () => {
		const r = compare(rs(['k', TEXT], ['n', INT4])(), exp, UNORDERED);
		expect(!r.pass && r.diff?.missing).toEqual(exp.rows);
	});

	it('matches float rows within tolerance even when they sort differently', () => {
		const e = rs(['k', TEXT], ['x', FLOAT8])(['a', '1.0000000000001'], ['a', '0.5'], ['b', '1']);
		const g = rs(['k', TEXT], ['x', FLOAT8])(['b', '1'], ['a', '1'], ['a', '0.5000000000001']);
		expect(compare(g, e, UNORDERED).pass).toBe(true);
	});

	it('cuts long diffs and says so', () => {
		const many = Array.from({ length: DIFF_LIMIT + 10 }, (_, i) => [String(i)]);
		const r = compare(rs(['n', INT4])(...many), rs(['n', INT4])(), UNORDERED);
		expect(!r.pass && r.diff?.extra.length).toBe(DIFF_LIMIT);
		expect(!r.pass && r.diff?.truncated).toBe(true);
	});

	it('passes two empty results', () => {
		expect(compare(rs(['n', INT4])(), rs(['n', INT4])(), UNORDERED).pass).toBe(true);
	});
});

describe('ordered rows', () => {
	const exp = rs(['k', TEXT], ['n', INT4])(['a', '3'], ['b', '2'], ['c', '1']);

	it('passes the same sequence', () => {
		expect(compare(rs(['k', TEXT], ['n', INT4])(['a', '3.0'], ['b', '2'], ['c', '1']), exp, ORDERED).pass).toBe(true);
	});

	it('says "wrong order" when only the order differs', () => {
		const r = compare(rs(['k', TEXT], ['n', INT4])(['a', '3'], ['c', '1'], ['b', '2']), exp, ORDERED);
		expect(r).toMatchObject({ pass: false, reason: { kind: 'wrong-order', row: 1 } });
		expect(!r.pass && r.message).toBe('The rows are right but in the wrong order (first difference at row 2).');
	});

	it('names the first wrong value', () => {
		const r = compare(rs(['k', TEXT], ['n', INT4])(['a', '3'], ['b', '5'], ['c', '1']), exp, ORDERED);
		expect(r).toMatchObject({
			pass: false,
			reason: { kind: 'value-mismatch', row: 1, column: 'n', col: 1, expected: '2', got: '5' }
		});
		expect(!r.pass && r.message).toBe('Row 2, column n: expected "2", got "5".');
	});

	it('names a NULL mismatch', () => {
		const r = compare(rs(['k', TEXT], ['n', INT4])(['a', '3'], ['b', null], ['c', '1']), exp, ORDERED);
		expect(!r.pass && r.message).toBe('Row 2, column n: expected "2", got NULL.');
	});

	it('reports the row count before order', () => {
		const r = compare(rs(['k', TEXT], ['n', INT4])(['c', '1'], ['b', '2']), exp, ORDERED);
		expect(r).toMatchObject({ pass: false, reason: { kind: 'row-count', expected: 3, got: 2 } });
	});
});

describe('limits', () => {
	it('fails more than 10,000 rows before anything else', () => {
		const rows = Array.from({ length: 10_001 }, () => ['1']);
		const r = compare(rs(['n', INT4], ['m', INT4])(...rows), rs(['n', INT4])(['1']), UNORDERED);
		expect(r).toMatchObject({ pass: false, reason: { kind: 'too-many-rows', limit: 10_000 } });
	});

	it('accepts exactly 10,000 rows', () => {
		const rows = Array.from({ length: 10_000 }, (_, i) => [String(i)]);
		expect(compare(rs(['n', INT4])(...rows), rs(['n', INT4])(...rows), UNORDERED).pass).toBe(true);
	});
});

describe('mixed float columns', () => {
	it('applies each float column its own tolerance', () => {
		// Column order: float4, text, float8. A float4 column gets a looser tolerance than float8.
		const e = rs(['a', FLOAT8], ['k', TEXT], ['b', FLOAT8])(['0.3333333333333333', 'x', '0.1']);
		const ok = rs(['a', FLOAT4], ['k', TEXT], ['b', FLOAT8])(['0.33333334', 'x', '0.1000000000000001']);
		const bad = rs(['a', FLOAT4], ['k', TEXT], ['b', FLOAT8])(['0.33333334', 'x', '0.1000001']);
		expect(compare(ok, e, UNORDERED).pass).toBe(true);
		expect(compare(ok, e, ORDERED).pass).toBe(true);
		expect(compare(bad, e, UNORDERED).pass).toBe(false);
		expect(compare(bad, e, ORDERED)).toMatchObject({ pass: false, reason: { kind: 'value-mismatch', column: 'b' } });
	});
});

describe('edge cases (chunk 20)', () => {
	it('matches float rows whose values only differ in the last bit, in any order', () => {
		const e = rs(['k', TEXT], ['a', FLOAT8])(['x', '0.1'], ['x', '0.30000000000000004'], ['y', '0.2']);
		const got = rs(['k', TEXT], ['a', FLOAT8])(['y', '0.20000000000000001'], ['x', '0.3'], ['x', '0.1']);
		expect(compare(got, e, UNORDERED).pass).toBe(true);
	});

	it('keeps -0 equal to 0, and NULL apart from 0, in float columns', () => {
		expect(compare(rs(['a', FLOAT8])(['-0']), rs(['a', FLOAT8])(['0']), UNORDERED).pass).toBe(true);
		expect(compare(rs(['a', FLOAT8])([null]), rs(['a', FLOAT8])(['0']), UNORDERED).pass).toBe(false);
	});

	it('compares int8 values past 2^53 exactly', () => {
		const e = rs(['n', INT8])(['9007199254740993']);
		expect(compare(rs(['n', INT8])(['9007199254740992']), e, UNORDERED).pass).toBe(false);
		expect(compare(rs(['n', NUMERIC])(['9007199254740993.0']), e, UNORDERED).pass).toBe(true);
	});

	it('compares a padded char(n) column as text, so the padding counts', () => {
		const BPCHAR = 1042;
		expect(compare(rs(['c', BPCHAR])(['ab  ']), rs(['c', TEXT])(['ab']), UNORDERED).pass).toBe(false);
	});

	it('says "wrong order" for float rows that match within the tolerance', () => {
		const e = rs(['a', FLOAT8])(['1'], ['2']);
		const got = rs(['a', FLOAT8])(['2'], ['1.0000000000000002']);
		expect(compare(got, e, ORDERED)).toMatchObject({ pass: false, reason: { kind: 'wrong-order', row: 0 } });
	});

	// Found in chunk 20, fixed in 21b: with two or more float columns, sorting both sides and
	// merging could pair rows wrongly when their first values differ within the tolerance.
	it('matches rows with two float columns whose first values differ within the tolerance', () => {
		const e = rs(['a', FLOAT8], ['b', FLOAT8])(['0.5', '0.25'], ['0.5000000000000001', '0.75']);
		const got = rs(['a', FLOAT8], ['b', FLOAT8])(['0.5000000000000001', '0.25'], ['0.5', '0.75']);
		expect(compare(got, e, UNORDERED).pass).toBe(true);
	});

	it('pairs rows when sorting by the first float column would pair them wrongly', () => {
		// Within 0.1 on `a`, so only `b` decides: (0, 2)↔(0.06, 2) and (0.08, 1)↔(0.05, 1).
		const opts = { ...UNORDERED, floatTolerance: 0.1 };
		const e = rs(['a', FLOAT8], ['b', FLOAT8])(['0', '2'], ['0.08', '1']);
		const got = rs(['a', FLOAT8], ['b', FLOAT8])(['0.05', '1'], ['0.06', '2']);
		expect(compare(got, e, opts).pass).toBe(true);
	});

	it('pairs float values that chain past the tolerance (0 ≈ 0.08 ≈ 0.16, but 0 ≉ 0.16)', () => {
		const opts = { ...UNORDERED, floatTolerance: 0.1 };
		const e = rs(['a', FLOAT8])(['0.08'], ['0']);
		// 0.08 first takes 0, then has to move over to 0.16 so that 0 can have 0.
		expect(compare(rs(['a', FLOAT8])(['0'], ['0.16']), e, opts).pass).toBe(true);
		expect(compare(rs(['a', FLOAT8])(['0.16'], ['0.2']), e, opts)).toMatchObject({
			pass: false,
			reason: { kind: 'rows-differ', missing: 1, extra: 1 },
			diff: { missingRows: [1], extraRows: [1] }
		});
	});

	it('keeps the diff minimal when float rows repeat', () => {
		const e = rs(['a', FLOAT8], ['b', FLOAT8])(['0.1', '0.2'], ['0.1', '0.2'], ['0.3', '0.4']);
		const got = rs(['a', FLOAT8], ['b', FLOAT8])(['0.1', '0.2'], ['0.30000000000000004', '0.4'], ['0.5', '0.4']);
		expect(compare(got, e, UNORDERED)).toMatchObject({
			pass: false,
			diff: { missingRows: [1], extraRows: [2] }
		});
	});

	it('matches 10,000 rows of two float columns quickly', () => {
		const rows = Array.from({ length: 10_000 }, (_, i) => [String(i / 7), String((i % 13) / 3)]);
		const shuffled = [...rows].reverse().map(([a, b]) => [String(Number(a) * (1 + 1e-12)), b]);
		const t0 = performance.now();
		expect(compare(rs(['a', FLOAT8], ['b', FLOAT8])(...shuffled), rs(['a', FLOAT8], ['b', FLOAT8])(...rows), UNORDERED).pass).toBe(true);
		expect(performance.now() - t0).toBeLessThan(3000); // a pairwise match would take far longer
	});
});

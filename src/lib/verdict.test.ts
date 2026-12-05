import { describe, expect, it } from 'vitest';
import type { RunOutcome } from './engine/client.svelte';
import type { ResultSet } from './engine/session';
import { compare } from './grader/compare';
import { diffMarks, reasonHint, submitAll, type CompareFailure, type TestState } from './verdict';

const INT4 = 23;
const TEXT = 25;
const rs = (...rows: (string | null)[][]): ResultSet => ({
	columns: [
		{ name: 'k', type: TEXT },
		{ name: 'n', type: INT4 }
	],
	rows
});
const ok = (result: ResultSet, ms = 1): RunOutcome => ({ kind: 'ok', result, ms });
const OPTS = { ordered: false, compareColumnNames: false };

function harness(outcomes: RunOutcome[], expected: ResultSet[]) {
	const log: [number, TestState][] = [];
	const ran: number[] = [];
	const verdict = submitAll({
		expected,
		compare: OPTS,
		run: async (i) => (ran.push(i), outcomes[i]),
		onTest: (i, s) => log.push([i, s])
	});
	return { verdict, log, ran };
}

describe('submitAll', () => {
	const a = rs(['a', '1']);
	const b = rs(['b', '2']);

	it('accepts when every test passes and adds up the time', async () => {
		const h = harness([ok(a, 1.5), ok(b, 2)], [a, b]);
		expect(await h.verdict).toEqual({ kind: 'accepted', total: 2, ms: 3.5 });
		expect(h.log).toEqual([
			[0, 'running'],
			[0, 'passed'],
			[1, 'running'],
			[1, 'passed']
		]);
	});

	it('stops at the first wrong answer and skips the rest', async () => {
		const h = harness([ok(a), ok(a), ok(a)], [a, b, a]);
		const v = await h.verdict;
		expect(v).toMatchObject({ kind: 'wrong', test: 1, total: 3, result: a });
		expect(v.kind === 'wrong' && v.failure.reason.kind).toBe('rows-differ');
		expect(h.ran).toEqual([0, 1]);
		expect(h.log.slice(-2)).toEqual([
			[1, 'failed'],
			[2, 'skipped']
		]);
	});

	it('reports errors and timeouts with the test they happened on', async () => {
		const err: RunOutcome = { kind: 'error', message: 'division by zero', line: 2, column: 9, code: '22012' };
		expect(await harness([ok(a), err], [a, a]).verdict).toEqual({
			kind: 'error',
			test: 1,
			total: 2,
			message: 'division by zero',
			line: 2,
			column: 9
		});
		const t: RunOutcome = { kind: 'timeout', seconds: 3 };
		expect(await harness([t], [a, a]).verdict).toEqual({ kind: 'timeout', test: 0, total: 2, seconds: 3 });
	});

	it('turns a query that never ran back to pending', async () => {
		const h = harness([{ kind: 'invalid', message: 'Write a query first.' }], [a, a]);
		expect(await h.verdict).toEqual({ kind: 'invalid', message: 'Write a query first.' });
		expect(h.log.slice(1)).toEqual([
			[0, 'pending'],
			[1, 'pending']
		]);
	});

	it('pauses between passed tests but not after the last', async () => {
		let pauses = 0;
		await submitAll({
			expected: [a, a, a],
			compare: OPTS,
			run: async () => ok(a),
			pause: async () => void pauses++
		});
		expect(pauses).toBe(2);
	});
});

const fail = (got: ResultSet, exp: ResultSet, ordered = false) => {
	const r = compare(got, exp, { ordered, compareColumnNames: false });
	if (r.pass) throw new Error('expected a failure');
	return r as CompareFailure;
};

describe('diffMarks', () => {
	const exp = rs(['a', '1'], ['b', '2'], ['c', '3']);

	it('marks missing rows on the expected side and extra rows on yours', () => {
		const m = diffMarks(fail(rs(['a', '1'], ['x', '9'], ['c', '3']), exp));
		expect([...m.expected]).toEqual([[1, 'missing']]);
		expect([...m.user]).toEqual([[1, 'extra']]);
		expect(m.cell).toBeUndefined();
	});

	it('marks the first out-of-place row on both sides for wrong order', () => {
		const m = diffMarks(fail(rs(['a', '1'], ['c', '3'], ['b', '2']), exp, true));
		expect([...m.user]).toEqual([[1, 'changed']]);
		expect([...m.expected]).toEqual([[1, 'changed']]);
	});

	it('names the wrong cell for a value mismatch', () => {
		const m = diffMarks(fail(rs(['a', '1'], ['b', '5'], ['c', '3']), exp, true));
		expect(m.cell).toEqual([1, 1]);
		expect(m.user.get(1)).toBe('extra');
		expect(m.expected.get(1)).toBe('missing');
	});

	it('marks nothing when the columns are wrong', () => {
		const m = diffMarks(fail({ columns: [{ name: 'k', type: TEXT }], rows: [['a']] }, exp));
		expect(m.user.size + m.expected.size).toBe(0);
	});
});

describe('reasonHint', () => {
	it('tells too many rows from too few', () => {
		expect(reasonHint({ kind: 'row-count', expected: 3, got: 5 })).toMatch(/^Too many rows/);
		expect(reasonHint({ kind: 'row-count', expected: 3, got: 1 })).toMatch(/^Too few rows/);
	});

	it('points at ORDER BY for wrong order and stays quiet when the reason is enough', () => {
		expect(reasonHint({ kind: 'wrong-order', row: 0 })).toMatch(/ORDER BY/);
		expect(reasonHint({ kind: 'rows-differ', missing: 1, extra: 1 })).toBeNull();
	});
});

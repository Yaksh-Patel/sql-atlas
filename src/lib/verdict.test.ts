import { describe, expect, it } from 'vitest';
import type { RunOutcome } from './engine/client.svelte';
import type { ResultSet } from './engine/session';
import { compare } from './grader/compare';
import {
	announceCustom,
	announceRun,
	announceVerdict,
	diffMarks,
	formatMs,
	reasonHint,
	runStat,
	submitAll,
	type CompareFailure,
	type TestState
} from './verdict';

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
			column: 9,
			code: '22012',
			position: null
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

	describe('a test past the time limit is run again with a longer one', () => {
		const t3: RunOutcome = { kind: 'timeout', seconds: 3 };
		function recheckHarness(outcomes: RunOutcome[], rechecks: RunOutcome[], expected: ResultSet[]) {
			const log: [number, TestState][] = [];
			const rechecked: number[] = [];
			let n = 0;
			const verdict = submitAll({
				expected,
				compare: OPTS,
				run: async (i) => outcomes[i],
				recheck: async (i) => (rechecked.push(i), rechecks[n++]),
				onTest: (i, s) => log.push([i, s])
			});
			return { verdict, log, rechecked };
		}

		it('right but slow: the test is marked slow, the rest still run, and the verdict says so', async () => {
			const h = recheckHarness([ok(a), t3, ok(a), t3], [ok(b, 8200), ok(a, 4100)], [a, b, a, a]);
			expect(await h.verdict).toEqual({
				kind: 'slow',
				total: 4,
				limit: 3,
				slow: [
					{ test: 1, ms: 8200 },
					{ test: 3, ms: 4100 }
				]
			});
			expect(h.rechecked).toEqual([1, 3]);
			expect(h.log.filter(([i]) => i === 1)).toEqual([
				[1, 'running'],
				[1, 'checking'],
				[1, 'slow']
			]);
			expect(h.log).toContainEqual([2, 'passed']);
		});

		it('a wrong answer after a slow test still wins', async () => {
			const v = await recheckHarness([t3, ok(a)], [ok(a, 5000)], [a, b]).verdict;
			expect(v).toMatchObject({ kind: 'wrong', test: 1 });
		});

		it('wrong output on the second run is a wrong answer, with the output to compare', async () => {
			const v = await recheckHarness([ok(a), t3, ok(a)], [ok(a, 9000)], [a, b, a]).verdict;
			expect(v).toMatchObject({ kind: 'wrong', test: 1, result: a });
		});

		it('past the longer limit too, or stopped: a timeout that says which', async () => {
			expect(await recheckHarness([t3], [{ kind: 'timeout', seconds: 20 }], [a, a]).verdict).toEqual({
				kind: 'timeout',
				test: 0,
				total: 2,
				seconds: 3,
				longer: 20
			});
			expect(
				await recheckHarness([t3], [{ kind: 'timeout', seconds: 20, stopped: true }], [a, a]).verdict
			).toEqual({ kind: 'timeout', test: 0, total: 2, seconds: 3, stopped: true });
		});

		it('an error on the second run is an error', async () => {
			const err: RunOutcome = { kind: 'error', message: 'out of memory', line: null, column: null, code: '53200' };
			expect(await recheckHarness([t3], [err], [a]).verdict).toMatchObject({ kind: 'error', test: 0 });
		});

		it('a run the user stopped is not run again', async () => {
			const h = recheckHarness([{ kind: 'timeout', seconds: 3, stopped: true }], [ok(a)], [a]);
			expect(await h.verdict).toEqual({ kind: 'timeout', test: 0, total: 1, seconds: 3, stopped: true });
			expect(h.rechecked).toEqual([]);
		});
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

describe('screen-reader announcements', () => {
	const exp = rs(['a', '1'], ['b', '2']);

	it('says how many rows a Run returned and whether they match the example', () => {
		expect(announceRun(ok(exp), compare(exp, exp, OPTS), false)).toBe(
			'Your query returned 2 rows; it matches the expected output for the example.'
		);
		const miss = compare(rs(['a', '1']), exp, OPTS);
		expect(announceRun(ok(rs(['a', '1'])), miss, false)).toMatch(
			/^Your query returned 1 row; it doesn't match the example: .+/
		);
		expect(announceRun(ok(exp), null, true)).toBe('The selection returned 2 rows.');
	});

	it('compares a custom-test Run with the reference solution, and says when the reference fails', () => {
		expect(announceCustom(ok(exp), ok(exp), compare(exp, exp, OPTS), false)).toBe(
			'Your query returned 2 rows; it matches the reference solution on the custom test.'
		);
		expect(announceCustom(ok(rs(['a', '1'])), ok(exp), compare(rs(['a', '1']), exp, OPTS), false)).toMatch(
			/^Your query returned 1 row; it doesn't match the reference solution on the custom test: .+/
		);
		const refError: RunOutcome = { kind: 'error', message: 'division by zero', line: 1, column: 1, code: '22012' };
		expect(announceCustom(ok(exp), refError, null, false)).toMatch(/reference solution doesn't handle this input/);
		expect(announceCustom({ kind: 'timeout', seconds: 3 }, null, null, false)).toMatch(/^Stopped after 3 seconds/);
		expect(announceCustom(ok(exp), null, null, true)).toBe('The selection returned 2 rows.');
	});

	it('gives the error line and message, and the timeout', () => {
		expect(
			announceRun({ kind: 'error', message: 'syntax error at end of input', line: 3, column: 1, code: null }, null, false)
		).toBe('Error on line 3: syntax error at end of input');
		expect(announceRun({ kind: 'timeout', seconds: 5 }, null, false)).toMatch(/^Stopped after 5 seconds/);
	});

	it('names the failing test for a verdict, and says Accepted plainly', () => {
		expect(announceVerdict({ kind: 'accepted', total: 6, ms: 3 })).toBe('Accepted: all 6 tests passed.');
		const failure = compare(rs(['a', '1']), exp, OPTS) as CompareFailure;
		expect(announceVerdict({ kind: 'wrong', test: 2, total: 6, result: rs(['a', '1']), failure })).toBe(
			`Wrong answer on test 3 of 6. ${failure.message}`
		);
		expect(
			announceVerdict({ kind: 'slow', total: 6, limit: 3, slow: [{ test: 4, ms: 4200 }, { test: 5, ms: 8150 }] })
		).toBe('Correct, but too slow: test 6 took 8.2 seconds; the limit is 3.');
		expect(announceVerdict({ kind: 'timeout', test: 0, total: 6, seconds: 5 })).toBe(
			'Time limit exceeded on test 1 of 6.'
		);
	});
});

describe('formatMs', () => {
	it('rounds a runtime: one decimal under 10 ms, whole and grouped from there', () => {
		expect(formatMs(13.200000286102295)).toBe('13');
		expect(formatMs(4.2700001)).toBe('4.3');
		expect(formatMs(0)).toBe('0.0');
		expect(formatMs(9.96)).toBe('10');
		expect(formatMs(1234.5)).toBe('1,235');
	});
});

describe('runStat', () => {
	it('gives the row count and the rounded runtime', () => {
		expect(runStat(4, 12.4000001, 10_000)).toBe('4 rows · 12 ms');
		expect(runStat(1, 3.21, 10_000)).toBe('1 row · 3.2 ms');
		expect(runStat(0, 0.5, 10_000)).toBe('0 rows · 0.5 ms');
		expect(runStat(2500, 41, 10_000)).toBe('2,500 rows · 41 ms');
		expect(runStat(10_001, 900, 10_000)).toBe('10,000+ rows · 900 ms');
	});
});

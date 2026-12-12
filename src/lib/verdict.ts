/**
 * Submit logic and the diff view's marks (ARCHITECTURE §5), kept out of components so they can
 * be unit-tested. Submit runs the tests in order and stops at the first failure. A test that goes
 * past the time limit is run once more with a longer one (`recheck`): if its output is then
 * right, the test is marked slow and the rest still run, so the verdict can say "correct, but
 * too slow" (chunk 12d) instead of a bare timeout.
 */
import type { RunOutcome } from './engine/client.svelte';
import type { ResultSet } from './engine/session';
import { compare, type CompareOptions, type CompareResult, type Reason } from './grader/compare';

export type TestState =
	| 'pending'
	| 'running'
	/** Went past the time limit; running again with a longer one. */
	| 'checking'
	| 'passed'
	/** Right output, but only with the longer limit. */
	| 'slow'
	| 'failed'
	| 'skipped';

/** A test whose output was right but which needed the longer limit. */
export interface SlowTest {
	test: number;
	/** How long the second run took. */
	ms: number;
}

export type CompareFailure = Extract<CompareResult, { pass: false }>;

export type SubmitVerdict =
	| { kind: 'accepted'; total: number; ms: number }
	| { kind: 'wrong'; test: number; total: number; result: ResultSet; failure: CompareFailure }
	| {
			kind: 'error';
			test: number;
			total: number;
			message: string;
			line: number | null;
			column: number | null;
			code: string | null;
			position: number | null;
	  }
	/** Right output on every test, but at least one needed more than `limit` seconds. */
	| { kind: 'slow'; total: number; limit: number; slow: SlowTest[] }
	/**
	 * Past `seconds` on `test`. `longer`: the second run's limit, which it also went past;
	 * `stopped`: the user stopped the second run. Neither when there was no second run.
	 */
	| { kind: 'timeout'; test: number; total: number; seconds: number; longer?: number; stopped?: true }
	| { kind: 'engine'; test: number; total: number; message: string }
	/** Caught before running anything: empty input, or not a SELECT. */
	| { kind: 'invalid'; message: string };

export interface SubmitOptions {
	expected: ResultSet[];
	compare: CompareOptions;
	run: (test: number) => Promise<RunOutcome>;
	/** Runs a test again with a longer limit, after `run` went past its own. */
	recheck?: (test: number) => Promise<RunOutcome>;
	/** Called as each test starts and finishes. */
	onTest?: (test: number, state: TestState) => void;
	/** Awaited after each passed test, so the progress strip can tick in visibly. */
	pause?: () => Promise<void>;
}

export async function submitAll(opts: SubmitOptions): Promise<SubmitVerdict> {
	const total = opts.expected.length;
	let ms = 0;
	const skipRest = (from: number) => {
		for (let k = from; k < total; k++) opts.onTest?.(k, 'skipped');
	};
	const slow: SlowTest[] = [];
	let limit = 0;
	for (let i = 0; i < total; i++) {
		opts.onTest?.(i, 'running');
		let r = await opts.run(i);
		let rechecked = false;
		if (r.kind === 'timeout' && !r.stopped && opts.recheck) {
			opts.onTest?.(i, 'checking');
			const first = r;
			r = await opts.recheck(i);
			if (r.kind === 'timeout') {
				opts.onTest?.(i, 'failed');
				skipRest(i + 1);
				return {
					kind: 'timeout',
					test: i,
					total,
					seconds: first.seconds,
					...(r.stopped ? { stopped: true as const } : { longer: r.seconds })
				};
			}
			rechecked = true;
			limit = first.seconds;
		}
		if (r.kind === 'invalid') {
			// Nothing ran: put every test back to pending.
			for (let k = 0; k < total; k++) opts.onTest?.(k, 'pending');
			return { kind: 'invalid', message: r.message };
		}
		if (r.kind !== 'ok') {
			opts.onTest?.(i, 'failed');
			skipRest(i + 1);
			if (r.kind === 'error') {
				return {
					kind: 'error',
					test: i,
					total,
					message: r.message,
					line: r.line,
					column: r.column,
					code: r.code,
					position: r.position ?? null
				};
			}
			if (r.kind === 'timeout') {
				return { kind: 'timeout', test: i, total, seconds: r.seconds, ...(r.stopped ? { stopped: true as const } : {}) };
			}
			return { kind: 'engine', test: i, total, message: r.message };
		}
		ms += r.ms;
		const c = compare(r.result, opts.expected[i], opts.compare);
		if (!c.pass) {
			opts.onTest?.(i, 'failed');
			skipRest(i + 1);
			return { kind: 'wrong', test: i, total, result: r.result, failure: c };
		}
		if (rechecked) {
			slow.push({ test: i, ms: r.ms });
			opts.onTest?.(i, 'slow');
		} else {
			opts.onTest?.(i, 'passed');
		}
		if (i < total - 1) await opts.pause?.();
	}
	if (slow.length) return { kind: 'slow', total, limit, slow };
	return { kind: 'accepted', total, ms };
}

export type RowMark = 'missing' | 'extra' | 'changed';

export interface DiffMarks {
	/** Marks on the user's output, by row index. */
	user: Map<number, RowMark>;
	/** Marks on the expected output, by row index. */
	expected: Map<number, RowMark>;
	/** The first wrong cell, [row, column], when one was named. */
	cell?: [number, number];
}

/** Which rows of each side to highlight for a failed comparison. */
export function diffMarks(failure: CompareFailure): DiffMarks {
	const user = new Map<number, RowMark>();
	const expected = new Map<number, RowMark>();
	const { reason, diff } = failure;
	if (diff) {
		for (const i of diff.missingRows) expected.set(i, 'missing');
		for (const i of diff.extraRows) user.set(i, 'extra');
	}
	if (reason.kind === 'wrong-order') {
		user.set(reason.row, 'changed');
		expected.set(reason.row, 'changed');
	}
	const cell: [number, number] | undefined =
		reason.kind === 'value-mismatch' ? [reason.row, reason.col] : undefined;
	return { user, expected, cell };
}

/** A nudge for the likely mistake behind a failure, or null when the reason says it all. */
export function reasonHint(reason: Reason): string | null {
	switch (reason.kind) {
		case 'wrong-order':
			return 'This problem grades row order. Check your ORDER BY against the statement, including tie-breakers.';
		case 'row-count':
			return reason.got > reason.expected
				? 'Too many rows: something keeps rows it should drop, such as a missing filter, a join that repeats rows, a GROUP BY that is too fine, or a ranking cutoff that lets too many through.'
				: 'Too few rows: something drops rows it should keep, such as a strict filter, an inner join that should be outer, a ranking cutoff that ignores ties, or NULLs.';
		case 'column-count':
			return 'Return exactly the columns the statement lists, in that order.';
		case 'column-names':
			return 'This problem checks column names: alias each column as the statement names it.';
		case 'too-many-rows':
			return 'A join without a matching condition pairs every row with every other row.';
		default:
			return null;
	}
}

// ---- Screen-reader announcements ----
// The results panel holds whole tables, so it is not a live region; one short polite line
// says what happened instead (the workspace's `[data-announce]`).

/**
 * A runtime in milliseconds for display, without the unit: one decimal under 10 ms (13.2000002
 * → "13", 4.27 → "4.3"), whole and grouped from there (1234.5 → "1,235").
 */
export const formatMs = (ms: number) =>
	Math.round(ms * 10) < 100 ? ms.toFixed(1) : Math.round(ms).toLocaleString('en');

/**
 * A Run's size and time for the results tab bar (chunk 21b): "4 rows · 12 ms". `max` is the
 * most rows the engine reads; one more means the query returned more than that.
 */
export const runStat = (rows: number, ms: number, max: number) =>
	`${rows > max ? `${max.toLocaleString('en')}+ rows` : plural(rows, 'row')} · ${formatMs(ms)} ms`;

/** Milliseconds as seconds with one decimal: 8200 → "8.2". */
export const seconds = (ms: number) => (ms / 1000).toFixed(1);

const plural = (n: number, one: string, many = `${one}s`) => `${n.toLocaleString('en')} ${n === 1 ? one : many}`;

/** One sentence for a Run's outcome. */
export function announceRun(
	outcome: RunOutcome,
	match: CompareResult | null,
	selection: boolean,
	/** What Run checked against: 'the example', or 'test 4' when pointed at a test. */
	where = 'the example'
): string {
	switch (outcome.kind) {
		case 'ok': {
			const n = outcome.result.rows.length;
			const rows = `${selection ? 'The selection' : 'Your query'} returned ${plural(n, 'row')}`;
			if (!match) return `${rows}.`;
			return match.pass
				? `${rows}; it matches the expected output for ${where}.`
				: `${rows}; it doesn't match ${where}: ${match.message}`;
		}
		case 'error':
			return `Error${outcome.line !== null ? ` on line ${outcome.line}` : ''}: ${outcome.message}`;
		case 'invalid':
			return outcome.message;
		case 'timeout':
			return `Stopped after ${outcome.seconds} seconds; PostgreSQL was restarted.`;
		default:
			return `PostgreSQL couldn't run your query. ${outcome.message}`;
	}
}

/** One sentence after a Run on a custom test, compared with the reference solution's output. */
export function announceCustom(
	user: RunOutcome,
	reference: RunOutcome | null,
	match: CompareResult | null,
	selection: boolean
): string {
	if (user.kind !== 'ok') return announceRun(user, null, selection);
	const rows = `${selection ? 'The selection' : 'Your query'} returned ${plural(user.result.rows.length, 'row')}`;
	if (selection) return `${rows}.`;
	if (reference && reference.kind !== 'ok')
		return `${rows}. The reference solution doesn't handle this input, so there is nothing to compare with.`;
	if (!match) return `${rows}.`;
	return match.pass
		? `${rows}; it matches the reference solution on the custom test.`
		: `${rows}; it doesn't match the reference solution on the custom test: ${match.message}`;
}

/** One sentence for a Submit's verdict. */
export function announceVerdict(v: SubmitVerdict): string {
	switch (v.kind) {
		case 'accepted':
			return `Accepted: all ${v.total} tests passed.`;
		case 'wrong':
			return `Wrong answer on test ${v.test + 1} of ${v.total}. ${v.failure.message}`;
		case 'error':
			return `Error on test ${v.test + 1} of ${v.total}: ${v.message}`;
		case 'slow': {
			const worst = v.slow.reduce((a, b) => (b.ms > a.ms ? b : a));
			return `Correct, but too slow: test ${worst.test + 1} took ${seconds(worst.ms)} seconds; the limit is ${v.limit}.`;
		}
		case 'timeout':
			return `Time limit exceeded on test ${v.test + 1} of ${v.total}.`;
		case 'engine':
			return `PostgreSQL couldn't run your query. ${v.message}`;
		default:
			return v.message;
	}
}

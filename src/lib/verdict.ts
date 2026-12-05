/**
 * Submit logic and the diff view's marks (ARCHITECTURE §5), kept out of components so they can
 * be unit-tested. Submit runs the tests in order and stops at the first failure.
 */
import type { RunOutcome } from './engine/client.svelte';
import type { ResultSet } from './engine/session';
import { compare, type CompareOptions, type CompareResult, type Reason } from './grader/compare';

export type TestState = 'pending' | 'running' | 'passed' | 'failed' | 'skipped';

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
	  }
	| { kind: 'timeout'; test: number; total: number; seconds: number }
	| { kind: 'engine'; test: number; total: number; message: string }
	/** Caught before running anything: empty input, or not a SELECT. */
	| { kind: 'invalid'; message: string };

export interface SubmitOptions {
	expected: ResultSet[];
	compare: CompareOptions;
	run: (test: number) => Promise<RunOutcome>;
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
	for (let i = 0; i < total; i++) {
		opts.onTest?.(i, 'running');
		const r = await opts.run(i);
		if (r.kind === 'invalid') {
			// Nothing ran: put every test back to pending.
			for (let k = 0; k < total; k++) opts.onTest?.(k, 'pending');
			return { kind: 'invalid', message: r.message };
		}
		if (r.kind !== 'ok') {
			opts.onTest?.(i, 'failed');
			skipRest(i + 1);
			if (r.kind === 'error') {
				return { kind: 'error', test: i, total, message: r.message, line: r.line, column: r.column };
			}
			if (r.kind === 'timeout') return { kind: 'timeout', test: i, total, seconds: r.seconds };
			return { kind: 'engine', test: i, total, message: r.message };
		}
		ms += r.ms;
		const c = compare(r.result, opts.expected[i], opts.compare);
		if (!c.pass) {
			opts.onTest?.(i, 'failed');
			skipRest(i + 1);
			return { kind: 'wrong', test: i, total, result: r.result, failure: c };
		}
		opts.onTest?.(i, 'passed');
		if (i < total - 1) await opts.pause?.();
	}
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

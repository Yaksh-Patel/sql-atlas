/**
 * Result comparison (ARCHITECTURE §5). Pure, no engine access: the build uses it for the quality
 * gates and the browser uses it to grade a submission, so the two always agree.
 *
 * Values arrive as Postgres text plus each column's type OID (engine/session.ts) and are
 * normalised by type:
 * - integer and numeric columns compare as exact decimals (`2` = `2.0` = `2.000`);
 * - float columns, and numeric columns when the problem sets `float_tolerance`, compare within a
 *   tolerance: |a − b| ≤ tol × max(1, |a|, |b|) (absolute near zero, relative for large values);
 * - everything else (text, booleans `t`/`f`, dates, UTC timestamps, intervals) compares as exact
 *   text, so case and whitespace count;
 * - NULL equals NULL and nothing else.
 * Rows compare as a multiset unless the problem is `ordered`.
 */
import { MAX_RESULT_ROWS, type Cell, type ResultSet } from '../engine/session';

export interface CompareOptions {
	ordered: boolean;
	compareColumnNames: boolean;
	floatTolerance?: number;
}

/** Tolerance for float columns when the problem doesn't set one. */
export const DEFAULT_FLOAT_TOLERANCE = 1e-9;
/** At most this many missing and extra rows are kept for the diff view. */
export const DIFF_LIMIT = 50;

export type Reason =
	| { kind: 'too-many-rows'; limit: number }
	| { kind: 'column-count'; expected: number; got: number }
	| { kind: 'column-names'; expected: string[]; got: string[] }
	| { kind: 'row-count'; expected: number; got: number }
	| { kind: 'rows-differ'; missing: number; extra: number }
	| {
			kind: 'value-mismatch';
			row: number;
			column: string;
			/** Index of `column`, for highlighting the cell. */
			col: number;
			expected: Cell;
			got: Cell;
	  }
	| { kind: 'wrong-order'; row: number };

export interface Diff {
	/** Expected rows the user's result lacks. */
	missing: Cell[][];
	/** Rows in the user's result that are not expected. */
	extra: Cell[][];
	/** Indexes into the expected rows of `missing`, for highlighting. */
	missingRows: number[];
	/** Indexes into the user's rows of `extra`. */
	extraRows: number[];
	/** True when either list was cut to DIFF_LIMIT. */
	truncated: boolean;
}

export type CompareResult =
	| { pass: true }
	| { pass: false; reason: Reason; message: string; diff?: Diff };

const INT_TYPES = new Set([20, 21, 23]); // int8, int2, int4
const NUMERIC = 1700;
const FLOAT4 = 700;
const FLOAT_TYPES = new Set([FLOAT4, 701]); // float4, float8
/** Smallest tolerance used when a `real` (float4) column is involved. */
const FLOAT4_TOLERANCE = 1e-6;

type ColumnKind = 'exact-number' | 'float' | 'text';

export function compare(user: ResultSet, expected: ResultSet, opts: CompareOptions): CompareResult {
	if (user.rows.length > MAX_RESULT_ROWS) {
		return fail({ kind: 'too-many-rows', limit: MAX_RESULT_ROWS });
	}
	if (user.columns.length !== expected.columns.length) {
		return fail({ kind: 'column-count', expected: expected.columns.length, got: user.columns.length });
	}
	if (opts.compareColumnNames) {
		const e = expected.columns.map((c) => c.name);
		const g = user.columns.map((c) => c.name);
		if (e.some((name, i) => name.toLowerCase() !== g[i].toLowerCase())) {
			return fail({ kind: 'column-names', expected: e, got: g });
		}
	}

	const kinds = expected.columns.map((c, i) => columnKind(user.columns[i].type, c.type, opts));
	const tol = columnTolerances(user, expected, kinds, opts);
	const exp = expected.rows.map((r, i) => toRow(r, i, kinds));
	const got = user.rows.map((r, i) => toRow(r, i, kinds));
	// Row.floats holds only the float columns, so the matchers take their tolerances in that order.
	const floatTol = tol.filter((_, k) => kinds[k] === 'float');
	const diff = multisetDiff(exp, got, floatTol);
	const sameMultiset = diff.missing.length === 0 && diff.extra.length === 0;

	if (exp.length !== got.length) {
		return fail({ kind: 'row-count', expected: exp.length, got: got.length }, diff);
	}
	if (!opts.ordered) {
		if (sameMultiset) return { pass: true };
		return fail({ kind: 'rows-differ', missing: diff.missing.length, extra: diff.extra.length }, diff);
	}
	for (let i = 0; i < exp.length; i++) {
		if (rowsEqual(exp[i], got[i], floatTol)) continue;
		if (sameMultiset) return fail({ kind: 'wrong-order', row: i });
		const c = Math.max(0, exp[i].cells.findIndex((_, k) => !cellsEqual(exp[i], got[i], k, kinds[k], tol[k])));
		return fail(
			{
				kind: 'value-mismatch',
				row: i,
				column: expected.columns[c].name,
				col: c,
				expected: expected.rows[i][c],
				got: user.rows[i][c]
			},
			diff
		);
	}
	return { pass: true };

	function fail(reason: Reason, d?: InternalDiff): CompareResult {
		const result: CompareResult = { pass: false, reason, message: describe(reason) };
		if (d) {
			const missing = d.missing.slice(0, DIFF_LIMIT);
			const extra = d.extra.slice(0, DIFF_LIMIT);
			result.diff = {
				missing: missing.map((r) => expected.rows[r.index]),
				extra: extra.map((r) => user.rows[r.index]),
				missingRows: missing.map((r) => r.index),
				extraRows: extra.map((r) => r.index),
				truncated: d.missing.length > DIFF_LIMIT || d.extra.length > DIFF_LIMIT
			};
		}
		return result;
	}
}

/**
 * Tolerance per column (only float columns use it). `real` (float4) holds about 7 significant
 * digits, so a column with float4 on either side gets at least FLOAT4_TOLERANCE.
 */
function columnTolerances(user: ResultSet, expected: ResultSet, kinds: ColumnKind[], opts: CompareOptions): number[] {
	const base = opts.floatTolerance ?? DEFAULT_FLOAT_TOLERANCE;
	return kinds.map((kind, k) =>
		kind === 'float' && (user.columns[k].type === FLOAT4 || expected.columns[k].type === FLOAT4)
			? Math.max(base, FLOAT4_TOLERANCE)
			: base
	);
}

function columnKind(userType: number, expectedType: number, opts: CompareOptions): ColumnKind {
	const isNumber = (t: number) => INT_TYPES.has(t) || t === NUMERIC || FLOAT_TYPES.has(t);
	if (!isNumber(userType) || !isNumber(expectedType)) return 'text';
	if (FLOAT_TYPES.has(userType) || FLOAT_TYPES.has(expectedType)) return 'float';
	if (opts.floatTolerance !== undefined && (userType === NUMERIC || expectedType === NUMERIC)) {
		return 'float';
	}
	return 'exact-number';
}

/**
 * A row split for matching: `key` holds every exactly-compared cell (and the NULL-ness of float
 * cells); `floats` holds the float values, compared with a tolerance.
 */
interface Row {
	index: number;
	cells: Cell[];
	key: string;
	floats: number[];
}

function toRow(cells: Cell[], index: number, kinds: ColumnKind[]): Row {
	const parts: string[] = [];
	const floats: number[] = [];
	kinds.forEach((kind, k) => {
		const v = cells[k];
		if (kind === 'float') {
			parts.push(v === null ? 'N' : 'f');
			floats.push(v === null ? 0 : parseFloatText(v));
		} else if (v === null) parts.push('N');
		else parts.push((kind === 'exact-number' ? 'n' : 's') + (kind === 'exact-number' ? canonicalDecimal(v) : v));
	});
	// Postgres text never contains NUL, so it is a safe separator.
	return { index, cells, key: parts.join('\u0000'), floats };
}

/** `-007.500` → `-7.5`, `0.00` → `0`, `NaN`/`Infinity` unchanged. */
export function canonicalDecimal(s: string): string {
	const m = /^([+-]?)(\d*)(?:\.(\d*))?$/.exec(s.trim());
	if (!m || (m[2] === '' && (m[3] ?? '') === '')) return s;
	const int = m[2].replace(/^0+/, '');
	const frac = (m[3] ?? '').replace(/0+$/, '');
	if (int === '' && frac === '') return '0';
	return (m[1] === '-' ? '-' : '') + (int || '0') + (frac ? '.' + frac : '');
}

function parseFloatText(s: string): number {
	return Number(s.trim()); // Postgres prints NaN, Infinity, -Infinity, 1e+20 …, all parseable.
}

function floatsEqual(a: number, b: number, tol: number): boolean {
	if (Number.isNaN(a) || Number.isNaN(b)) return Number.isNaN(a) && Number.isNaN(b);
	if (a === b) return true;
	if (!Number.isFinite(a) || !Number.isFinite(b)) return false;
	return Math.abs(a - b) <= tol * Math.max(1, Math.abs(a), Math.abs(b));
}

function rowsEqual(a: Row, b: Row, tol: number[]): boolean {
	return a.key === b.key && a.floats.every((x, k) => floatsEqual(x, b.floats[k], tol[k]));
}

function cellsEqual(a: Row, b: Row, col: number, kind: ColumnKind, tol: number): boolean {
	const x = a.cells[col];
	const y = b.cells[col];
	if (x === null || y === null) return x === y;
	if (kind === 'float') return floatsEqual(parseFloatText(x), parseFloatText(y), tol);
	if (kind === 'exact-number') return canonicalDecimal(x) === canonicalDecimal(y);
	return x === y;
}

interface InternalDiff {
	missing: Row[];
	extra: Row[];
}

/**
 * Multiset difference: the largest pairing of expected and user rows that are equal, and the
 * rows left over on each side.
 *
 * Exactly compared cells are matched by key, in O(n). Float cells need care: "equal within the
 * tolerance" isn't transitive, so sorting both sides and merging can pair rows wrongly when two
 * or more float columns differ within it (chunk 20's bug). So each float column's values (both
 * sides together) are first cut into clusters: sorted, a new cluster starting wherever the next
 * value isn't within the tolerance of the previous one. Values within the tolerance of each
 * other always share a cluster, so only rows with the same key and the same cluster in every
 * float column can pair. When every cluster of a group spans no more than the tolerance (the
 * normal case: equal values, or values a few ulps apart), any row pairs with any other and the
 * group is matched by count. Otherwise (a chain of values each within the tolerance of the
 * next) the group gets an exact bipartite matching.
 */
function multisetDiff(expected: Row[], got: Row[], tol: number[]): InternalDiff {
	const rows = [...expected, ...got];
	const cluster: number[][] = rows.map(() => []);
	/** Per float column, per cluster: every pair of its values is within the tolerance. */
	const tight: boolean[][] = tol.map(() => []);
	tol.forEach((t, k) => {
		const order = rows.map((_, r) => r).sort((a, b) => orderFloats(rows[a].floats[k], rows[b].floats[k]));
		let id = -1;
		let first = 0;
		let prev = 0;
		for (const r of order) {
			const v = rows[r].floats[k];
			if (id < 0 || !floatsEqual(prev, v, t)) {
				if (id >= 0) tight[k][id] = floatsEqual(first, prev, t);
				id++;
				first = v;
			}
			cluster[r][k] = id;
			prev = v;
		}
		if (id >= 0) tight[k][id] = floatsEqual(first, prev, t);
	});

	const groups = new Map<string, { exp: Row[]; got: Row[]; tight: boolean }>();
	rows.forEach((row, r) => {
		const id = row.key + '\u0000' + cluster[r].join(',');
		let g = groups.get(id);
		if (!g) {
			g = { exp: [], got: [], tight: cluster[r].every((c, k) => tight[k][c]) };
			groups.set(id, g);
		}
		(r < expected.length ? g.exp : g.got).push(row);
	});

	const missing: Row[] = [];
	const extra: Row[] = [];
	for (const g of groups.values()) {
		if (g.tight) {
			missing.push(...g.exp.slice(g.got.length));
			extra.push(...g.got.slice(g.exp.length));
		} else {
			const pair = maxMatching(g.exp, g.got, tol);
			g.exp.forEach((row, i) => pair[i] < 0 && missing.push(row));
			const used = new Set(pair);
			g.got.forEach((row, j) => !used.has(j) && extra.push(row));
		}
	}
	// Report in the order the rows appeared.
	missing.sort((x, y) => x.index - y.index);
	extra.sort((x, y) => x.index - y.index);
	return { missing, extra };
}

/**
 * Maximum bipartite matching (augmenting paths, iterative) between rows that are equal within
 * the tolerance: for each of `a`, the index into `b` it pairs with, or -1. Only used for a group
 * whose float values chain past the tolerance, which is small in practice.
 */
function maxMatching(a: Row[], b: Row[], tol: number[]): number[] {
	const adj = a.map((x) => b.flatMap((y, j) => (rowsEqual(x, y, tol) ? [j] : [])));
	const pairA = a.map(() => -1);
	const pairB = b.map(() => -1);
	for (let root = 0; root < a.length; root++) {
		const seen = new Set<number>();
		// Depth-first search for a free row of `b`; each frame is a row of `a` and its next edge.
		const stack: { i: number; e: number }[] = [{ i: root, e: 0 }];
		while (stack.length) {
			const top = stack[stack.length - 1];
			if (top.e >= adj[top.i].length) {
				stack.pop();
				continue;
			}
			const j = adj[top.i][top.e++];
			if (seen.has(j)) continue;
			seen.add(j);
			if (pairB[j] < 0) {
				// Flip the path: each row on the stack takes the `b` row it reached.
				let jj = j;
				for (let s = stack.length - 1; s >= 0; s--) {
					const i = stack[s].i;
					const old = pairA[i];
					pairA[i] = jj;
					pairB[jj] = i;
					jj = old;
				}
				break;
			}
			stack.push({ i: pairB[j], e: 0 });
		}
	}
	return pairA;
}

function orderFloats(x: number, y: number): number {
	if (Number.isNaN(x) || Number.isNaN(y)) return Number(Number.isNaN(x)) - Number(Number.isNaN(y));
	return x < y ? -1 : x > y ? 1 : 0;
}

const show = (v: Cell) => (v === null ? 'NULL' : JSON.stringify(v));
const plural = (n: number, word: string) => `${n.toLocaleString('en')} ${word}${n === 1 ? '' : 's'}`;

/** One plain-English sentence for the first difference found. */
export function describe(reason: Reason): string {
	switch (reason.kind) {
		case 'too-many-rows':
			return `Your query returned more than ${reason.limit.toLocaleString('en')} rows. Check for a join that multiplies rows.`;
		case 'column-count':
			return `Expected ${plural(reason.expected, 'column')}, got ${reason.got}.`;
		case 'column-names':
			return `Column names differ: expected (${reason.expected.join(', ')}), got (${reason.got.join(', ')}).`;
		case 'row-count':
			return `Expected ${plural(reason.expected, 'row')}, got ${reason.got}.`;
		case 'rows-differ':
			return `Right number of rows, but ${plural(reason.missing, 'expected row')} ${reason.missing === 1 ? 'is' : 'are'} missing and ${plural(reason.extra, 'row')} ${reason.extra === 1 ? 'is' : 'are'} not expected.`;
		case 'value-mismatch':
			return `Row ${reason.row + 1}, column ${reason.column}: expected ${show(reason.expected)}, got ${show(reason.got)}.`;
		case 'wrong-order':
			return `The rows are right but in the wrong order (first difference at row ${reason.row + 1}).`;
	}
}

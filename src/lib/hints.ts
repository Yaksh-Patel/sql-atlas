/**
 * Hint text → plain and code parts, for the Hints tab (chunk 21b). Problem authors write hints
 * as plain text (docs/CONTENT.md §7): names in `backticks`, and SQL only in the last hint. Older
 * problems' last hints carry their SQL without backticks, so for a last hint with no backticks the
 * SQL runs are found by `findSql`. The parts are rendered as Svelte text, so nothing in a hint is
 * ever read as HTML. Pure, so it prerenders.
 */
import { highlightSql, type Segment } from './sql-highlight';

export interface HintPart {
	text: string;
	/** Inline code (a name, or SQL in the last hint). */
	code: boolean;
	/** Highlighted SQL, for code in the last hint. */
	sql?: Segment[];
}

/** Splits `hint` into plain text and code. `last`: the problem's last hint, the one that may show SQL. */
export function hintParts(hint: string, last: boolean): HintPart[] {
	const spans = hint.includes('`') ? backtickSpans(hint) : last ? findSql(hint) : [];
	const parts: HintPart[] = [];
	let at = 0;
	for (const [from, to, inner = [from, to]] of spans) {
		if (from > at) parts.push({ text: hint.slice(at, from), code: false });
		const text = hint.slice(inner[0], inner[1]);
		parts.push(last ? { text, code: true, sql: highlightSql(text) } : { text, code: true });
		at = to;
	}
	if (at < hint.length || parts.length === 0) parts.push({ text: hint.slice(at), code: false });
	return parts;
}

type Span = [from: number, to: number, inner?: [number, number]];

/** `` `name` `` spans; a lone backtick stays as text. */
function backtickSpans(s: string): Span[] {
	const out: Span[] = [];
	for (const m of s.matchAll(/`([^`]+)`/g)) {
		const from = m.index!;
		out.push([from, from + m[0].length, [from + 1, from + m[0].length - 1]]);
	}
	return out;
}

// ---- Finding SQL in a sentence ----
// A small tokenizer and a few rules, checked against every last hint in problems/ (hints.test.ts
// pins the tricky ones). In these hints SQL keywords are written in capitals and prose isn't, so:
// a run starts at a keyword, a function call, a name with `_` or `.`, a string literal, or a
// bracket holding one of those, and goes on while the next token can carry on an expression.

type Kind = 'ws' | 'word' | 'str' | 'num' | 'op' | 'open' | 'close' | 'comma' | 'ellipsis' | 'punct';
interface Token {
	kind: Kind;
	text: string;
	from: number;
	to: number;
}

const TOKEN = new RegExp(
	[
		/(?<ws>\s+)/,
		/(?<str>'(?:[^']|'')*')/,
		/(?<num>\d+(?:\.\d+)?)/,
		// Names (dotted, as in `p.play_id`), prose words with hyphens or an apostrophe.
		/(?<word>[A-Za-z_][\w]*(?:\.[A-Za-z_]\w*)*(?:-[A-Za-z]\w*)*(?:'[a-z]+)?)/,
		/(?<op>::|->>|->|\|\||<=|>=|<>|!=|[=<>+\-*/%])/,
		/(?<open>\()/,
		/(?<close>\))/,
		/(?<comma>,)/,
		/(?<ellipsis>…)/,
		/(?<punct>[\s\S])/
	]
		.map((r) => r.source)
		.join('|'),
	'gy'
);

function tokenize(s: string): Token[] {
	const out: Token[] = [];
	TOKEN.lastIndex = 0;
	for (let m = TOKEN.exec(s); m; m = TOKEN.exec(s)) {
		const kind = Object.entries(m.groups!).find(([, v]) => v !== undefined)![0] as Kind;
		out.push({ kind, text: m[0], from: m.index, to: m.index + m[0].length });
		if (TOKEN.lastIndex >= s.length) break;
	}
	return out;
}

/** Keywords after which an operand follows: a plain word there is a name, not prose. */
const EXPECT = new Set(
	'SELECT FROM JOIN ON WHERE AND OR NOT THEN ELSE WHEN AS BY CASE HAVING IN IS BETWEEN LIKE ILIKE DISTINCT WITH USING LIMIT OFFSET INTERVAL DATE TIME TIMESTAMP OVER WINDOW LATERAL EXISTS SET VALUES'.split(
		' '
	)
);
const KEYWORDS = new Set([
	...EXPECT,
	...'ALL ANY SOME ASC DESC NULLS FIRST LAST NULL TRUE FALSE END UNION INTERSECT EXCEPT ROW ROWS RANGE UNBOUNDED PRECEDING FOLLOWING CURRENT PARTITION ORDER GROUP LEFT RIGHT INNER OUTER FULL CROSS RECURSIVE FILTER WITHIN ROLLUP CUBE GROUPING SETS COUNT SUM AVG MIN MAX ROUND COALESCE NULLIF LAG LEAD RANK DENSE_RANK ROW_NUMBER NTILE FIRST_VALUE LAST_VALUE PERCENTILE_CONT PERCENT_RANK CUME_DIST STRING_AGG LEAST GREATEST EXTRACT CAST EPOCH'.split(
		' '
	)
]);
const SET_OPS = new Set(['UNION', 'INTERSECT', 'EXCEPT']);
/** What may follow a table alias (`employees e LEFT JOIN …`). */
const AFTER_ALIAS = new Set('ON JOIN LEFT RIGHT INNER FULL CROSS WHERE USING GROUP ORDER HAVING WINDOW UNION LIMIT'.split(' '));
/** Prose words that never carry on an expression. */
const STOP = new Set(
	'the a an that this these those it its is are was be of to for with then and or not but so as by on in at from into per whose which where when while each every only also than if else all any over between'.split(
		' '
	)
);

/** Spans of SQL in a hint written without backticks. */
export function findSql(s: string): Span[] {
	const all = tokenize(s);
	const toks = all.filter((t) => t.kind !== 'ws');
	// Matching brackets, by index into `toks`.
	const match = new Map<number, number>();
	const stack: number[] = [];
	toks.forEach((t, i) => {
		if (t.kind === 'open') stack.push(i);
		else if (t.kind === 'close' && stack.length) match.set(stack.pop()!, i);
	});

	const adjacent = (i: number) => toks[i + 1] && toks[i + 1].from === toks[i].to;
	const isKeyword = (i: number) => {
		const t = toks[i];
		return t?.kind === 'word' && KEYWORDS.has(t.text);
	};
	const isFunc = (i: number) => toks[i]?.kind === 'word' && toks[i + 1]?.kind === 'open' && adjacent(i);
	const isName = (i: number) =>
		toks[i]?.kind === 'word' && (/[_.]/.test(toks[i].text) || (toks[i + 1]?.text === '::' && adjacent(i)));
	const isPlain = (i: number) => toks[i]?.kind === 'word' && !isKeyword(i) && !isFunc(i) && !isName(i);
	const isStop = (i: number) => isPlain(i) && STOP.has(toks[i].text.toLowerCase());
	/** A bracket that holds SQL, not a prose aside like "(or …)". */
	const sqlGroup = (i: number): boolean => {
		const end = match.get(i);
		if (end === undefined || isStop(i + 1)) return false;
		for (let k = i + 1; k < end; k++) if (strong(k) || plainLead(k)) return true;
		return false;
	};
	const strong = (i: number): boolean =>
		isKeyword(i) || isFunc(i) || isName(i) || toks[i]?.kind === 'str' || (toks[i]?.kind === 'open' && sqlGroup(i));
	/** A plain word that starts an expression: `day - (…)`, `spend > (SELECT …)`. */
	const plainLead = (i: number) =>
		isPlain(i) &&
		!isStop(i) &&
		toks[i + 1]?.kind === 'op' &&
		toks[i + 1].text !== '::' &&
		(strong(i + 2) || toks[i + 2]?.kind === 'num' || (isPlain(i + 2) && !isStop(i + 2)));
	/** After a plain name, what may come next inside SQL. */
	const fitsAfterName = (i: number): boolean => {
		const t = toks[i];
		if (!t) return true;
		if (isKeyword(i)) return true;
		if (['op', 'comma', 'close', 'open', 'ellipsis', 'str'].includes(t.kind)) return true;
		if (t.kind === 'punct') return /[.;:]/.test(t.text);
		return isPlain(i) && isKeyword(i + 1) && AFTER_ALIAS.has(toks[i + 1].text);
	};

	const endsAfterSetOp = (i: number): boolean => {
		const t = toks[i];
		if (!t || isKeyword(i)) return true;
		return t.kind === 'comma' || t.kind === 'close' || (t.kind === 'punct' && /[.;:]/.test(t.text));
	};

	const spans: Span[] = [];
	let i = 0;
	while (i < toks.length) {
		if (!(strong(i) || plainLead(i))) {
			i++;
			continue;
		}
		const start = i;
		/** The last token was an operator, an opening keyword or a comma: an operand comes next. */
		let expect = true;
		let prevKeyword = '';
		let prevName = false;
		let prevOp = '';
		let beforeKeyword = '';
		let end = i; // last token in the run (inclusive)
		while (i < toks.length) {
			const t = toks[i];
			let ok = false;
			let nextExpect = false;
			let name = false;
			if (t.kind === 'open') {
				const close = match.get(i);
				if (close !== undefined) {
					end = i = close;
					expect = false;
					prevKeyword = beforeKeyword = prevOp = '';
					prevName = false;
					i++;
					continue;
				}
			} else if (isKeyword(i)) {
				ok = true;
				nextExpect = EXPECT.has(t.text);
			} else if (isFunc(i) || isName(i) || t.kind === 'str' || t.kind === 'ellipsis') {
				ok = true;
				name = isName(i);
			} else if (t.kind === 'op') {
				ok = true;
				nextExpect = true;
			} else if (t.kind === 'num') {
				ok = expect;
			} else if (t.kind === 'comma') {
				ok = strong(i + 1);
				nextExpect = true;
			} else if (isPlain(i)) {
				// A type after `::`, an alias after AS, a window name after OVER.
				if (prevOp === '::' || prevKeyword === 'AS' || prevKeyword === 'OVER') ok = true;
				// A query's name after a set operator: `(pc INTERSECT console) EXCEPT mobile, …`.
				else if (SET_OPS.has(prevKeyword) || (prevKeyword === 'ALL' && SET_OPS.has(beforeKeyword)))
					ok = !isStop(i) && endsAfterSetOp(i + 1);
				else if (expect) ok = !isStop(i) && fitsAfterName(i + 1);
				// A table alias: `employees e LEFT JOIN …`.
				else if (prevName) ok = isKeyword(i + 1) && AFTER_ALIAS.has(toks[i + 1].text);
				name = true;
			}
			if (!ok) break;
			end = i;
			expect = nextExpect;
			beforeKeyword = prevKeyword;
			prevKeyword = isKeyword(i) ? t.text : '';
			prevOp = t.kind === 'op' ? t.text : '';
			prevName = name;
			i++;
		}
		// A run that is only a lone operator or comma isn't SQL; one that ends on one gives it back.
		while (end > start && ['op', 'comma'].includes(toks[end].kind) && toks[end].text !== '::') end--;
		// A lone keyword that is also an English word, with prose straight after it, is prose:
		// "a LEFT JOIN whose ON holds the conditions". At a clause's end it stays code ("in the same SELECT").
		const loneWord = end === start && isKeyword(start) && STOP.has(toks[start].text.toLowerCase()) && isPlain(start + 1);
		if (end >= start && !loneWord && (strong(start) || plainLead(start))) spans.push([toks[start].from, toks[end].to]);
		i = Math.max(i, end + 1);
	}
	return spans;
}

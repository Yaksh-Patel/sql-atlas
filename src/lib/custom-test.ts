/**
 * Custom tests (chunk 12b): a solver writes their own input rows, Run shows their output beside
 * the reference solution's output on the same rows. Nothing hidden is checked, and Submit and
 * the solved status never see it.
 *
 * The input is SQL text, but only `INSERT INTO <problem table> [(columns)] VALUES (…), …;` with
 * plain values is accepted, and that is checked here, before anything reaches the engine (the
 * worker checks again). Plain values are numbers, 'strings', NULL, DEFAULT, TRUE/FALSE, typed
 * literals (DATE '2024-01-01') and casts ('2024-01-01'::date). No function calls, no subqueries,
 * no other statements. Postgres then validates the values themselves (a bad date, a missing
 * foreign key), and those errors are shown like any other.
 */

/**
 * Longest input accepted: room for a copy of the biggest generated test (~310 KB). The progress
 * store has the same limit (`MAX_TEST_INPUT` in progress/merge.ts; a unit test keeps them equal).
 */
export const MAX_INPUT = 512 * 1024;

/** The custom test's name in the store. One per problem for now; the store keeps a list. */
export const CUSTOM_TEST_NAME = 'Custom test';

export type InputCheck =
	| { ok: true; rows: number }
	| { ok: false; message: string; line: number; column: number };

// Sticky (`y`) regexes match at `lastIndex` without copying the rest of the text, so a 300 KB
// input tokenizes in linear time.
const NUMBER = /(?:[0-9][0-9_]*(?:\.[0-9_]*)?|\.[0-9][0-9_]*)(?:[eE][+-]?[0-9]+)?/y;
const WORD = /[A-Za-z_][A-Za-z0-9_$]*/y;
const at = (re: RegExp, src: string, i: number) => {
	re.lastIndex = i;
	return re.exec(src)![0];
};

type Tok =
	| { k: 'word'; v: string; at: number }
	| { k: 'ident'; v: string; at: number } // "quoted identifier"
	| { k: 'string'; at: number }
	| { k: 'number'; at: number }
	| { k: 'punct'; v: string; at: number }
	| { k: 'eof'; at: number };

class InputError extends Error {
	constructor(
		message: string,
		readonly at: number
	) {
		super(message);
	}
}

/** Type names that may start a typed literal (`DATE '2024-01-01'`) or follow `::`. */
const TYPE_WORDS = new Set([
	'date', 'time', 'timestamp', 'timestamptz', 'timetz', 'interval', 'with', 'without', 'zone',
	'numeric', 'decimal', 'int', 'integer', 'int2', 'int4', 'int8', 'smallint', 'bigint', 'real',
	'float', 'float4', 'float8', 'double', 'precision', 'text', 'varchar', 'char', 'character',
	'varying', 'boolean', 'bool', 'json', 'jsonb'
]);

function tokenize(src: string): Tok[] {
	const out: Tok[] = [];
	let i = 0;
	const n = src.length;
	while (i < n) {
		const c = src[i];
		if (/\s/.test(c)) {
			i++;
		} else if (src.startsWith('--', i)) {
			const nl = src.indexOf('\n', i);
			i = nl === -1 ? n : nl + 1;
		} else if (src.startsWith('/*', i)) {
			// Postgres block comments nest.
			const start = i;
			let depth = 0;
			for (; i < n; i++) {
				if (src.startsWith('/*', i)) (depth++, i++);
				else if (src.startsWith('*/', i)) {
					depth--;
					i++;
					if (depth === 0) break;
				}
			}
			if (depth !== 0) throw new InputError('This comment is never closed (no */).', start);
			i++;
		} else if (c === "'" || ((c === 'E' || c === 'e') && src[i + 1] === "'")) {
			const start = i;
			const escapes = c !== "'";
			i += escapes ? 2 : 1;
			for (;;) {
				if (i >= n) throw new InputError("This text value is never closed (no ending ').", start);
				if (escapes && src[i] === '\\') i += 2;
				else if (src[i] === "'") {
					if (src[i + 1] === "'") i += 2;
					else break;
				} else i++;
			}
			i++;
			out.push({ k: 'string', at: start });
		} else if (c === '"') {
			const start = i;
			let v = '';
			i++;
			for (;;) {
				if (i >= n) throw new InputError('This quoted name is never closed (no ending ").', start);
				if (src[i] === '"') {
					if (src[i + 1] === '"') (v += '"', (i += 2));
					else break;
				} else v += src[i++];
			}
			i++;
			out.push({ k: 'ident', v, at: start });
		} else if (/[0-9]/.test(c) || (c === '.' && /[0-9]/.test(src[i + 1] ?? ''))) {
			out.push({ k: 'number', at: i });
			i += at(NUMBER, src, i).length;
		} else if (/[A-Za-z_]/.test(c)) {
			const w = at(WORD, src, i);
			out.push({ k: 'word', v: w.toLowerCase(), at: i });
			i += w.length;
		} else if (src.startsWith('::', i)) {
			out.push({ k: 'punct', v: '::', at: i });
			i += 2;
		} else {
			// Any other character is a token of its own; the parser says why it doesn't fit.
			const ch = String.fromCodePoint(src.codePointAt(i)!);
			out.push({ k: 'punct', v: ch, at: i });
			i += ch.length;
		}
	}
	out.push({ k: 'eof', at: n });
	return out;
}

const PLAIN_VALUES =
	"Only plain values can go in a row: numbers, 'text', NULL, DEFAULT, TRUE, FALSE, and casts like '2024-03-01'::date.";

/**
 * Checks that `src` is only INSERT … VALUES statements into the given tables (the problem's own,
 * unqualified). Returns the number of rows on success, or a message with a 1-based position.
 */
export function checkTestInput(src: string, tables: readonly string[]): InputCheck {
	try {
		if (src.length > MAX_INPUT)
			throw new InputError(`A custom test can be at most ${MAX_INPUT / 1024} KB of text.`, 0);
		return { ok: true, rows: parse(tokenize(src), tables) };
	} catch (e) {
		if (!(e instanceof InputError)) throw e;
		const { line, column } = lineColumnAt(src, e.at);
		return { ok: false, message: e.message, line, column };
	}
}

function parse(toks: Tok[], tables: readonly string[]): number {
	let i = 0;
	let rows = 0;
	const peek = () => toks[i];
	const isPunct = (v: string) => peek().k === 'punct' && (peek() as { v: string }).v === v;
	const isWord = (v: string) => peek().k === 'word' && (peek() as { v: string }).v === v;
	const show = (t: Tok) =>
		t.k === 'eof' ? 'the end' : t.k === 'word' || t.k === 'punct' ? `"${t.v}"` : t.k === 'ident' ? `"${t.v}"` : 'a value';
	const expectPunct = (v: string, what: string) => {
		if (!isPunct(v)) throw new InputError(`Expected ${what} here, found ${show(peek())}.`, peek().at);
		i++;
	};
	const expectWord = (v: string, what: string) => {
		if (!isWord(v)) throw new InputError(`Expected ${what} here, found ${show(peek())}.`, peek().at);
		i++;
	};
	const name = (what: string): { v: string; quoted: boolean; at: number } => {
		const t = peek();
		if (t.k === 'word') return (i++, { v: t.v, quoted: false, at: t.at });
		if (t.k === 'ident') return (i++, { v: t.v, quoted: true, at: t.at });
		throw new InputError(`Expected ${what} here, found ${show(t)}.`, t.at);
	};
	const tableList = tables.join(', ');

	const typeName = () => {
		const t = peek();
		if (t.k !== 'word' && t.k !== 'ident') throw new InputError(`Expected a type name after ::.`, t.at);
		i++;
		while (peek().k === 'word' && TYPE_WORDS.has((peek() as { v: string }).v)) i++;
		if (isPunct('(')) {
			i++;
			for (;;) {
				if (peek().k !== 'number') throw new InputError('Expected a number in the type here.', peek().at);
				i++;
				if (isPunct(',')) i++;
				else break;
			}
			expectPunct(')', '")"');
		}
		if (isPunct('[')) (i++, expectPunct(']', '"]"'));
	};

	const value = () => {
		const t = peek();
		if (isPunct('+') || isPunct('-')) {
			i++;
			const v = peek();
			if (v.k !== 'number' && v.k !== 'string') throw new InputError(`Expected a number after the sign. ${PLAIN_VALUES}`, v.at);
			i++;
		} else if (t.k === 'number' || t.k === 'string') {
			i++;
		} else if (t.k === 'word' && ['null', 'default', 'true', 'false'].includes(t.v)) {
			i++;
		} else if (t.k === 'word' && TYPE_WORDS.has(t.v)) {
			// A typed literal: DATE '2024-03-01', TIMESTAMP WITH TIME ZONE '…'.
			while (peek().k === 'word' && TYPE_WORDS.has((peek() as { v: string }).v)) i++;
			if (peek().k !== 'string') throw new InputError(`Expected a 'quoted' value after the type name. ${PLAIN_VALUES}`, peek().at);
			i++;
		} else if (t.k === 'punct' && t.v === '(') {
			throw new InputError(`A value can't be a subquery or a group in brackets. ${PLAIN_VALUES}`, t.at);
		} else {
			throw new InputError(`${show(t)} isn't a plain value. ${PLAIN_VALUES}`, t.at);
		}
		while (isPunct('::')) (i++, typeName());
		if (isPunct('(') || isPunct('.')) throw new InputError(`Function calls can't be used in a row. ${PLAIN_VALUES}`, peek().at);
	};

	const row = () => {
		expectPunct('(', 'a row in brackets, like (1, \'text\')');
		value();
		while (isPunct(',')) (i++, value());
		expectPunct(')', 'a comma or the closing ")" of the row');
		rows++;
	};

	for (;;) {
		while (isPunct(';')) i++;
		const t = peek();
		if (t.k === 'eof') return rows;
		if (!isWord('insert')) {
			throw new InputError(
				`Only INSERT INTO … VALUES statements can go in a custom test${t.k === 'word' ? `, not ${t.v.toUpperCase()}` : ''}.`,
				t.at
			);
		}
		i++;
		expectWord('into', 'INTO');
		const tbl = name('a table name');
		if (isPunct('.'))
			throw new InputError(`Write the table name on its own, without a schema (one of: ${tableList}).`, tbl.at);
		const known = tables.some((x) => (tbl.quoted ? x === tbl.v : x.toLowerCase() === tbl.v));
		if (!known) throw new InputError(`"${tbl.v}" isn't one of this problem's tables (${tableList}).`, tbl.at);
		if (isWord('as')) throw new InputError('Leave out the table alias.', peek().at);
		if (isPunct('(')) {
			i++;
			name('a column name');
			while (isPunct(',')) (i++, name('a column name'));
			expectPunct(')', 'a comma or the closing ")" of the column list');
		}
		expectWord('values', 'VALUES (a SELECT, DEFAULT VALUES or OVERRIDING clause is not allowed)');
		row();
		while (isPunct(',')) (i++, row());
		if (peek().k !== 'eof' && !isPunct(';')) {
			const after = peek();
			throw new InputError(
				after.k === 'word' && after.v === 'on'
					? 'ON CONFLICT and other clauses after VALUES are not allowed.'
					: after.k === 'word' && after.v === 'returning'
						? 'RETURNING is not allowed.'
						: `Expected ";" or a comma and another row here, found ${show(after)}.`,
				after.at
			);
		}
	}
}

/** 1-based line and column of a 0-based offset, counting code points like the editor. */
function lineColumnAt(src: string, at: number): { line: number; column: number } {
	const before = src.slice(0, at);
	const line = before.split('\n').length;
	const column = [...before.slice(before.lastIndexOf('\n') + 1)].length + 1;
	return { line, column };
}

/**
 * A new custom test's text: the example's INSERTs without the test header, plus a commented
 * template for each table the example leaves empty.
 */
export function exampleInput(
	sampleSql: string,
	tables: readonly { name: string; columns: readonly { name: string }[] }[]
): string {
	const body = withoutHeader(sampleSql);
	const used = new Set(
		[...body.matchAll(/insert\s+into\s+"?([a-z_][a-z0-9_]*)"?/gi)].map((m) => m[1].toLowerCase())
	);
	const empty = tables
		.filter((t) => !used.has(t.name.toLowerCase()))
		.map((t) => `-- INSERT INTO ${t.name} (${t.columns.map((c) => c.name).join(', ')}) VALUES\n--     (…);`);
	const head = "-- Your own test data: change these rows, then Run. Only INSERT … VALUES statements.";
	return [head, body, ...empty].filter(Boolean).join('\n\n') + '\n';
}

/** A custom test's text copied from one of the problem's tests (from a failed Submit). */
export function testInput(setupSql: string, n: number, name: string): string {
	const head = `-- Copied from test ${n} (${name.replace(/\n/g, ' ')}). Change these rows, then Run.`;
	return `${head}\n\n${withoutHeader(setupSql)}\n`;
}

/** A test file's SQL without its `-- name:` / `-- checks:` header. */
function withoutHeader(sql: string): string {
	const lines = sql.replace(/\r\n/g, '\n').split('\n');
	while (lines.length && /^\s*--\s*(name|checks)\s*:/i.test(lines[0])) lines.shift();
	while (lines.length && lines[0].trim() === '') lines.shift();
	return lines.join('\n').trimEnd();
}

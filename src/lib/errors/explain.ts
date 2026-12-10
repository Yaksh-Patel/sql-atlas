/**
 * "Explain this error" (chunk 12h): a plain-English line under Postgres's own message saying what
 * it means and what to try. A static catalogue, all in the browser: rules keyed on SQLSTATE plus a
 * message pattern, tried in order; the first that applies wins. No rule → no help (Postgres's
 * message shows on its own, as before).
 *
 * Text uses backticks for code (`amount`); `ErrorHelp.svelte` and the editor's tooltip render
 * those as code. Every rule carries sample queries, and `explain.test.ts` runs each one in PGlite
 * against `SAMPLE_SCHEMA`, so a PGlite upgrade that rewords a message fails a test instead of
 * silently dropping the help.
 */
import { lookupFunction, FUNCTIONS } from '../editor/functions';

export interface ErrorHelp {
	/** The rule that matched; also `data-error-help` in the page. */
	id: string;
	/** What the error means, one line. */
	meaning: string;
	/** What to try, one line. */
	fix: string;
}

export interface ErrorInput {
	message: string;
	code: string | null;
	/** 1-based character offset into `sql`, when Postgres reported one. */
	position?: number | null;
}

export interface ErrorContext {
	/** The SQL that ran (or was checked), so positions and names can be read from it. */
	sql?: string;
	/** The problem's tables, for "did you mean" suggestions. */
	tables?: { name: string; columns: { name: string }[] }[];
}

interface Ctx {
	sql: string;
	tables: { name: string; columns: { name: string }[] }[];
	position: number | null;
	/** The token Postgres pointed at, and the tokens before it (nearest last). */
	at: Token | null;
	before: Token[];
}

type Help = { meaning: string; fix: string };

export interface Rule {
	id: string;
	/** SQLSTATE. */
	code: string;
	/** Matched against Postgres's message; groups go to `build`. */
	match: RegExp;
	/** Queries that raise this error against `SAMPLE_SCHEMA` and get this rule. */
	samples: string[];
	build(m: RegExpExecArray, c: Ctx): Help | null;
}

/** The tables the samples run against (the unit test loads them). */
export const SAMPLE_SCHEMA = `
CREATE TABLE customers (id int PRIMARY KEY, name text, city text);
CREATE TABLE orders (id int PRIMARY KEY, customer_id int REFERENCES customers, amount numeric(10,2),
  status text, placed_at timestamp, order_date date);
INSERT INTO customers VALUES (1, 'Asha', 'Pune');
INSERT INTO orders VALUES (1, 1, 0, 'paid', '2024-01-01 10:00', '2024-01-01'),
  (2, 1, 5, 'open', '2024-01-02 11:00', '2024-01-02');`;

// ---------------------------------------------------------------- small helpers

/** Code span: backticks inside a name are dropped so they can't break the markup. */
const c = (s: string) => '`' + s.replace(/`/g, '') + '`';

/** Postgres's long type names, shortened as people write them. */
function typeName(t: string): string {
	return t
		.trim()
		.replace(/^timestamp without time zone$/, 'timestamp')
		.replace(/^timestamp with time zone$/, 'timestamptz')
		.replace(/^time without time zone$/, 'time')
		.replace(/^character varying$/, 'varchar')
		.replace(/^unknown$/, 'text');
}

const OPERATOR_NAMES: Record<string, string> = { '~~': 'LIKE', '~~*': 'ILIKE', '!~~': 'NOT LIKE', '!~~*': 'NOT ILIKE' };

/** Optimal-string-alignment distance (edits, with swaps of neighbours counting one). */
export function editDistance(a: string, b: string): number {
	a = a.toLowerCase();
	b = b.toLowerCase();
	const d: number[][] = Array.from({ length: a.length + 1 }, (_, i) => [i, ...Array(b.length).fill(0)]);
	for (let j = 1; j <= b.length; j++) d[0][j] = j;
	for (let i = 1; i <= a.length; i++) {
		for (let j = 1; j <= b.length; j++) {
			const cost = a[i - 1] === b[j - 1] ? 0 : 1;
			d[i][j] = Math.min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + cost);
			if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) {
				d[i][j] = Math.min(d[i][j], d[i - 2][j - 2] + 1);
			}
		}
	}
	return d[a.length][b.length];
}

/** The closest of `names` to `word`, if close enough to be a typo; never `word` itself. */
export function closest(word: string, names: Iterable<string>): string | null {
	const max = word.length <= 2 ? 0 : word.length <= 5 ? 1 : word.length <= 9 ? 2 : 3;
	let best: string | null = null;
	let bestD = Infinity;
	for (const n of names) {
		if (n.toLowerCase() === word.toLowerCase()) continue;
		const dist = editDistance(word, n);
		if (dist <= max && dist < bestD) [best, bestD] = [n, dist];
	}
	return best;
}

/** "`a`, `b` and `c`" (at most `limit`, then "…"). */
function list(names: string[], limit = 6): string {
	const shown = names.slice(0, limit).map(c);
	if (names.length > limit) return shown.join(', ') + ', …';
	return shown.length <= 1 ? shown.join('') : `${shown.slice(0, -1).join(', ')} and ${shown.at(-1)}`;
}

// ---------------------------------------------------------------- a tiny SQL tokenizer

interface Token {
	/** As written. */
	text: string;
	/** Upper case for words, as written otherwise. */
	up: string;
	kind: 'word' | 'quoted' | 'string' | 'number' | 'punct';
	/** 0-based start offset. */
	from: number;
	/** Bracket depth the token sits at. */
	depth: number;
}

export function tokenize(sql: string): Token[] {
	const out: Token[] = [];
	let depth = 0;
	let i = 0;
	while (i < sql.length) {
		const ch = sql[i];
		if (/\s/.test(ch)) {
			i++;
			continue;
		}
		if (sql.startsWith('--', i)) {
			const nl = sql.indexOf('\n', i);
			i = nl === -1 ? sql.length : nl + 1;
			continue;
		}
		if (sql.startsWith('/*', i)) {
			const end = sql.indexOf('*/', i + 2);
			i = end === -1 ? sql.length : end + 2;
			continue;
		}
		const from = i;
		let kind: Token['kind'];
		if (ch === "'" || ch === '"') {
			i++;
			while (i < sql.length) {
				if (sql[i] === ch && sql[i + 1] === ch) i += 2;
				else if (sql[i] === ch) {
					i++;
					break;
				} else i++;
			}
			kind = ch === "'" ? 'string' : 'quoted';
		} else if (/[A-Za-z_]/.test(ch)) {
			while (i < sql.length && /[\w$]/.test(sql[i])) i++;
			kind = 'word';
		} else if (/\d/.test(ch)) {
			while (i < sql.length && /[\d.]/.test(sql[i])) i++;
			kind = 'number';
		} else {
			i++;
			kind = 'punct';
		}
		const text = sql.slice(from, i);
		if (text === ')') depth = Math.max(0, depth - 1);
		out.push({ text, up: kind === 'word' ? text.toUpperCase() : text, kind, from, depth });
		if (text === '(') depth++;
	}
	return out;
}

/** Bracket balance: `(` minus `)`, outside strings and comments. */
const openBrackets = (tokens: Token[]) =>
	tokens.reduce((n, t) => n + (t.text === '(' ? 1 : t.text === ')' ? -1 : 0), 0);

/** Every word that names something in the query: tables, CTEs and aliases (`AS x`, `orders o`). */
function aliasesOf(sql: string): string[] {
	const out: string[] = [];
	for (const m of sql.matchAll(/\bAS\s+("?)(\w+)\1/gi)) out.push(m[2]);
	return out;
}

/** The table an alias stands for (`orders o`, `orders AS o`), or the name itself if it is a table. */
function tableOfAlias(alias: string, c: Ctx): string | null {
	const lower = alias.toLowerCase();
	if (c.tables.some((t) => t.name === lower)) return lower;
	const re = new RegExp(`\\b(\\w+)\\s+(?:AS\\s+)?${alias.replace(/\W/g, '')}\\b`, 'gi');
	for (const m of c.sql.matchAll(re)) {
		const t = m[1].toLowerCase();
		if (c.tables.some((x) => x.name === t)) return t;
	}
	return null;
}

const mentions = (sql: string, name: string) => new RegExp(`\\b${name}\\b`, 'i').test(sql);

// ---------------------------------------------------------------- word lists

/** Words that start a clause, in the order a SELECT must use them. */
const CLAUSE_ORDER: Record<string, number> = {
	FROM: 0,
	WHERE: 1,
	GROUP: 2,
	HAVING: 3,
	WINDOW: 4,
	ORDER: 5,
	LIMIT: 6,
	OFFSET: 6,
	FETCH: 6
};
const CLAUSE_LABEL: Record<string, string> = { GROUP: 'GROUP BY', ORDER: 'ORDER BY' };

/** Reserved words people try as names (a table, column or alias). */
const RESERVED_NAMES = new Set(
	'ORDER USER GROUP TABLE COLUMN CHECK DEFAULT END LIMIT OFFSET DESC ASC WINDOW PRIMARY REFERENCES ANALYSE ANALYZE BOTH LEADING TRAILING ONLY SELECT FROM WHERE TO DO FOR CASE WHEN THEN ELSE AND OR NOT ALL ANY SOME IN ON AS CAST FETCH INTO HAVING UNION EXCEPT INTERSECT WITH UNIQUE USING'.split(
		' '
	)
);

/** Keywords a typo is likely aimed at. */
const KEYWORDS = [
	'SELECT', 'FROM', 'WHERE', 'GROUP', 'ORDER', 'HAVING', 'LIMIT', 'OFFSET', 'JOIN', 'INNER', 'LEFT',
	'RIGHT', 'FULL', 'OUTER', 'CROSS', 'UNION', 'EXCEPT', 'INTERSECT', 'DISTINCT', 'BETWEEN', 'CASE',
	'WHEN', 'THEN', 'ELSE', 'PARTITION', 'OVER', 'WITH', 'RECURSIVE', 'LATERAL', 'NULLS', 'FILTER',
	'ILIKE', 'EXISTS', 'INTERVAL', 'ASC', 'DESC'
];

/** Any SQL keyword (not a typo of one, not a name). */
const ALL_KEYWORDS = new Set([
	...KEYWORDS,
	...RESERVED_NAMES,
	'BY', 'IS', 'NULL', 'TRUE', 'FALSE', 'LIKE', 'ROWS', 'RANGE', 'PRECEDING', 'FOLLOWING', 'CURRENT',
	'ROW', 'UNBOUNDED', 'FIRST', 'LAST', 'NATURAL', 'ARRAY', 'EXTRACT', 'WITHIN', 'DATE', 'TIMESTAMP'
]);

/**
 * Functions from other databases (MySQL, SQL Server, Oracle, SQLite) and what Postgres uses
 * instead. Names in lower case, as Postgres reports them.
 */
const FOREIGN_FUNCTIONS: Record<string, string> = {
	datediff: 'Subtract dates: `end_date - start_date` gives whole days (cast timestamps with `::date` first).',
	date_add: 'Add an interval: `order_date + INTERVAL \'7 days\'`.',
	dateadd: 'Add an interval: `order_date + INTERVAL \'7 days\'`.',
	date_sub: 'Subtract an interval: `order_date - INTERVAL \'7 days\'`.',
	timestampdiff: 'Subtract and read the part you need: `EXTRACT(EPOCH FROM b - a) / 3600` gives hours.',
	date_format: 'Use `TO_CHAR(placed_at, \'YYYY-MM\')`.',
	str_to_date: 'Use `TO_DATE(text, \'YYYY-MM-DD\')`.',
	datepart: 'Use `DATE_PART(\'year\', placed_at)` or `EXTRACT(YEAR FROM placed_at)`.',
	year: 'Use `EXTRACT(YEAR FROM order_date)`.',
	month: 'Use `EXTRACT(MONTH FROM order_date)`.',
	day: 'Use `EXTRACT(DAY FROM order_date)`.',
	getdate: 'Use `NOW()` for the time, `CURRENT_DATE` for the date.',
	curdate: 'Use `CURRENT_DATE`.',
	sysdate: 'Use `NOW()` for the time, `CURRENT_DATE` for the date.',
	ifnull: 'Use `COALESCE(x, 0)`.',
	isnull: 'Use `COALESCE(x, 0)` (or `x IS NULL` to test for NULL).',
	nvl: 'Use `COALESCE(x, 0)`.',
	iif: 'Use `CASE WHEN … THEN … ELSE … END`.',
	len: 'Use `LENGTH(text)`.',
	char_length: 'Use `LENGTH(text)`.',
	instr: 'Use `STRPOS(text, \'x\')` or `POSITION(\'x\' IN text)`.',
	charindex: 'Use `STRPOS(text, \'x\')` or `POSITION(\'x\' IN text)`.',
	locate: 'Use `STRPOS(text, \'x\')` or `POSITION(\'x\' IN text)`.',
	substring_index: 'Use `SPLIT_PART(text, \',\', 1)`.',
	group_concat: 'Use `STRING_AGG(x::text, \',\')`.',
	listagg: 'Use `STRING_AGG(x::text, \',\')`.',
	median: 'Use `PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY x)`.'
};

// ---------------------------------------------------------------- the rules

export const RULES: Rule[] = [
	// ---- Grouping and aggregates (42803) ----
	{
		id: 'group-by',
		code: '42803',
		match: /column "(?:[^"]+\.)?([^"]+)" must appear in the GROUP BY clause/,
		samples: [
			'SELECT customer_id, amount FROM orders GROUP BY customer_id',
			'SELECT customer_id, COUNT(*) FROM orders GROUP BY customer_id ORDER BY amount'
		],
		build: ([, col], x) => {
			if (/\bGROUP\s+BY\b/i.test(x.sql)) {
				return {
					meaning: `The query is grouped, so each group can hold many ${c(col)} values and Postgres can't pick one to show.`,
					fix: `Add ${c(col)} to GROUP BY, or wrap it in an aggregate such as ${c(`MAX(${col})`)} or ${c(`SUM(${col})`)}.`
				};
			}
			return null; // no GROUP BY: the next rule
		}
	},
	{
		id: 'group-by-missing',
		code: '42803',
		match: /column "(?:[^"]+\.)?([^"]+)" must appear in the GROUP BY clause/,
		samples: ['SELECT customer_id, COUNT(*) FROM orders'],
		build: ([, col]) => ({
			meaning: `An aggregate (such as ${c('COUNT')} or ${c('SUM')}) folds every row into one, so ${c(col)} has no single value to show beside it.`,
			fix: `Add ${c(`GROUP BY ${col}`)} for one row per ${c(col)}, or wrap ${c(col)} in an aggregate too.`
		})
	},
	{
		id: 'aggregate-in-where',
		code: '42803',
		match: /aggregate functions are not allowed in (WHERE|JOIN conditions)/,
		samples: [
			'SELECT customer_id FROM orders WHERE SUM(amount) > 10 GROUP BY customer_id',
			'SELECT id FROM orders WHERE amount > AVG(amount)'
		],
		build: ([, where]) =>
			where === 'WHERE'
				? {
						meaning: 'WHERE filters single rows before any grouping, so it can\'t use totals such as `SUM` or `AVG`.',
						fix: 'Filter groups with HAVING (after GROUP BY), or compare with a total from a subquery: `amount > (SELECT AVG(amount) FROM orders)`.'
					}
				: {
						meaning: 'A join condition compares single rows, so it can\'t use totals such as `SUM` or `COUNT`.',
						fix: 'Aggregate in a subquery or CTE first, then join to its result.'
					}
	},
	{
		id: 'nested-aggregate',
		code: '42803',
		match: /aggregate function calls cannot be nested/,
		samples: ['SELECT SUM(COUNT(*)) FROM orders', 'SELECT MAX(AVG(amount)) FROM orders GROUP BY customer_id'],
		build: () => ({
			meaning: 'One aggregate can\'t sit directly inside another at the same level.',
			fix: 'Aggregate in a subquery or CTE first, then aggregate its result outside (or use a window: `SUM(COUNT(*)) OVER ()`).'
		})
	},

	// ---- Names: columns, tables, aliases ----
	{
		id: 'column-case',
		code: '42703',
		match: /column "([^"]+)" does not exist/,
		samples: ['SELECT "Amount" FROM orders'],
		build: ([, name], x) => {
			if (name === name.toLowerCase()) return null;
			const real = x.tables.flatMap((t) => t.columns.map((col) => col.name)).find((n) => n === name.toLowerCase());
			if (!real || !x.sql.includes(`"${name}"`)) return null;
			return {
				meaning: `Double quotes make a name case-sensitive, so ${c(`"${name}"`)} isn't the column ${c(real)}.`,
				fix: `Drop the quotes (${c(name)}) or write it in lower case: ${c(real)}.`
			};
		}
	},
	{
		id: 'double-quoted-text',
		code: '42703',
		match: /column "([^"]+)" does not exist/,
		samples: ["SELECT id FROM orders WHERE status = \"paid\""],
		build: ([, name], x) => {
			if (!x.sql.includes(`"${name}"`)) return null;
			return {
				meaning: `Double quotes name a column in Postgres, so ${c(`"${name}"`)} is read as a column, not as text.`,
				fix: `Put text in single quotes: ${c(`'${name}'`)}.`
			};
		}
	},
	{
		id: 'alias-in-where',
		code: '42703',
		match: /column "([^"]+)" does not exist/,
		samples: ['SELECT amount * 2 AS doubled FROM orders WHERE doubled > 1'],
		build: ([, name], x) => {
			if (!aliasesOf(x.sql).some((a) => a.toLowerCase() === name.toLowerCase())) return null;
			if (x.tables.some((t) => t.columns.some((col) => col.name === name))) return null;
			return {
				meaning: `${c(name)} is an alias from the SELECT list, and WHERE and HAVING are worked out before SELECT gives it that name.`,
				fix: `Repeat the expression instead of ${c(name)}, or wrap the query in a subquery or CTE and use ${c(name)} outside it.`
			};
		}
	},
	{
		id: 'column-qualified',
		code: '42703',
		match: /column (\w+)\.(\w+) does not exist/,
		samples: ['SELECT o.amout FROM orders o', 'SELECT o.name FROM orders o JOIN customers c ON c.id = o.customer_id'],
		build: ([, alias, col], x) => {
			const table = tableOfAlias(alias, x);
			if (!table) return null;
			const cols = x.tables.find((t) => t.name === table)!.columns.map((k) => k.name);
			const elsewhere = x.tables.find((t) => t.name !== table && t.columns.some((k) => k.name === col));
			const label = table === alias ? c(table) : `${c(alias)} (${c(table)})`;
			if (elsewhere) {
				return {
					meaning: `${label} has no column ${c(col)}; ${c(col)} is a column of ${c(elsewhere.name)}.`,
					fix: `Use the alias of ${c(elsewhere.name)} (join it first if the query doesn't read it yet).`
				};
			}
			const near = closest(col, cols);
			return {
				meaning: `${label} has no column ${c(col)}.`,
				fix: near ? `Did you mean ${c(`${alias}.${near}`)}?` : `Its columns are ${list(cols)}.`
			};
		}
	},
	{
		id: 'column-unknown',
		code: '42703',
		match: /column "([^"]+)" does not exist/,
		samples: ['SELECT amout FROM orders', 'SELECT name FROM orders', 'SELECT zzz FROM orders'],
		build: ([, name], x) => {
			const owner = x.tables.find((t) => t.columns.some((k) => k.name === name));
			if (owner && !mentions(x.sql, owner.name)) {
				return {
					meaning: `${c(name)} is a column of ${c(owner.name)}, which this query doesn't read.`,
					fix: `Join ${c(owner.name)} (or select from it) to use ${c(name)}.`
				};
			}
			const names = [...x.tables.flatMap((t) => t.columns.map((k) => k.name)), ...aliasesOf(x.sql)];
			const near = closest(name, new Set(names));
			return {
				meaning: `None of the tables this query reads has a column named ${c(name)}.`,
				fix: near
					? `Did you mean ${c(near)}?`
					: 'Check the spelling against the Tables tab. A CTE or subquery has only the columns its own SELECT lists.'
			};
		}
	},
	{
		id: 'table-unknown',
		code: '42P01',
		match: /relation "([^"]+)" does not exist/,
		samples: ['SELECT * FROM ordes', 'SELECT * FROM payments'],
		build: ([, name], x) => {
			const ctes = [...x.sql.matchAll(/(?:\bWITH\s+(?:RECURSIVE\s+)?|,\s*)(\w+)\s*(?:\([^)]*\)\s*)?AS\s*\(/gi)].map((m) => m[1]);
			const names = [...x.tables.map((t) => t.name), ...ctes];
			const near = closest(name, names);
			return {
				meaning: `There's no table named ${c(name)}.`,
				fix: near
					? `Did you mean ${c(near)}?`
					: x.tables.length
						? `This problem's tables are ${list(x.tables.map((t) => t.name))}.`
						: 'Check the spelling against the Tables tab.'
			};
		}
	},
	{
		id: 'missing-from',
		code: '42P01',
		match: /missing FROM-clause entry for table "([^"]+)"/,
		samples: ['SELECT x.id FROM orders', 'SELECT c.name FROM orders o'],
		build: ([, alias]) => ({
			meaning: `${c(`${alias}.`)} refers to a table or alias that isn't in this query's FROM or JOIN.`,
			fix: `Add the table to FROM or JOIN with the alias ${c(alias)}, or change the prefix to an alias the query defines.`
		})
	},
	{
		id: 'alias-required',
		code: '42P01',
		match: /invalid reference to FROM-clause entry for table "([^"]+)"/,
		samples: ['SELECT id FROM orders o WHERE orders.id = 1'],
		build: ([, table], x) => {
			const alias = new RegExp(`\\b${table}\\s+(?:AS\\s+)?(\\w+)`, 'i').exec(x.sql)?.[1];
			const named = alias && !ALL_KEYWORDS.has(alias.toUpperCase()) ? alias : null;
			return {
				meaning: `Once ${c(table)} has an alias, the query has to call it by that alias.`,
				fix: named ? `Write ${c(`${named}.`)} instead of ${c(`${table}.`)}.` : `Use the alias instead of ${c(table)}.`
			};
		}
	},
	{
		id: 'ambiguous-column',
		code: '42702',
		match: /column reference "([^"]+)" is ambiguous/,
		samples: ['SELECT id FROM orders JOIN customers ON customers.id = orders.customer_id'],
		build: ([, col], x) => {
			const owners = x.tables.filter((t) => t.columns.some((k) => k.name === col) && mentions(x.sql, t.name));
			return {
				meaning: `More than one table in the query has a column ${c(col)}, so Postgres can't tell which you mean.`,
				fix:
					owners.length >= 2
						? `Put the table (or its alias) in front: ${owners.map((t) => c(`${t.name}.${col}`)).join(' or ')}.`
						: `Put the table or its alias in front, such as ${c(`o.${col}`)}.`
			};
		}
	},
	{
		id: 'duplicate-alias',
		code: '42712',
		match: /table name "([^"]+)" specified more than once/,
		samples: ['SELECT * FROM orders o JOIN orders o ON true'],
		build: ([, name]) => ({
			meaning: `Two tables in FROM or JOIN have the same name ${c(name)}.`,
			fix: 'Give each its own alias. A table joined to itself needs two: `FROM orders a JOIN orders b ON …`.'
		})
	},

	// ---- Syntax (42601): most specific first, a general line last ----
	{
		id: 'backtick',
		code: '42601',
		match: /syntax error/,
		samples: ['SELECT `id` FROM orders'],
		build: (_, x) =>
			tokenize(x.sql).some((t) => t.text === '`')
				? {
						meaning: 'Postgres doesn\'t quote names with backticks (that\'s MySQL).',
						fix: 'Remove them, or use double quotes for a name that needs quoting: `"order"`.'
					}
				: null
	},
	{
		id: 'limit-comma',
		code: '42601',
		match: /LIMIT #,# syntax is not supported/,
		samples: ['SELECT id FROM orders LIMIT 1, 2'],
		build: (_, x) => {
			const m = /\bLIMIT\s+(\d+)\s*,\s*(\d+)/i.exec(x.sql);
			return {
				meaning: 'Postgres has no `LIMIT offset, count` (that\'s MySQL).',
				fix: m ? `Write ${c(`LIMIT ${m[2]} OFFSET ${m[1]}`)}.` : 'Write `LIMIT count OFFSET skip`.'
			};
		}
	},
	{
		id: 'top',
		code: '42601',
		match: /syntax error at or near/,
		samples: ['SELECT TOP 1 id FROM orders'],
		build: (_, x) =>
			x.before.at(-1)?.up === 'TOP'
				? { meaning: 'Postgres has no `TOP` (that\'s SQL Server).', fix: 'Put `LIMIT 1` at the end of the query instead.' }
				: null
	},
	{
		id: 'unterminated-string',
		code: '42601',
		match: /unterminated quoted (string|identifier)/,
		samples: ["SELECT 'abc FROM orders", 'SELECT "abc FROM orders'],
		build: ([, what]) =>
			what === 'string'
				? {
						meaning: 'A `\'` opens a text value that never closes.',
						fix: 'Add the closing `\'`. To put a quote inside text, double it: `\'it\'\'s\'`.'
					}
				: { meaning: 'A `"` opens a quoted name that never closes.', fix: 'Add the closing `"`, or remove the quote (text values take single quotes).' }
	},
	{
		id: 'trailing-comma',
		code: '42601',
		match: /syntax error at or near "([^"]+)"/,
		samples: ['SELECT id, amount, FROM orders', 'WITH a AS (SELECT 1 AS x), SELECT * FROM a', 'SELECT id FROM orders WHERE status IN (\'a\', )'],
		build: ([, near], x) => {
			if (x.before.at(-1)?.text !== ',') return null;
			const up = near.toUpperCase();
			if (!(up in CLAUSE_ORDER) && !['SELECT', ')', 'JOIN', 'ON', 'UNION', 'LEFT', 'INNER'].includes(up)) return null;
			return {
				meaning: `There's a comma right before ${c(near)}, so Postgres expected one more item.`,
				fix: 'Remove the comma after the last item in the list.'
			};
		}
	},
	{
		id: 'over-brackets',
		code: '42601',
		match: /syntax error at or near/,
		samples: ['SELECT SUM(id) OVER FROM orders'],
		build: (_, x) =>
			x.before.at(-1)?.up === 'OVER' && x.at?.text !== '('
				? { meaning: '`OVER` needs brackets after it, even when they\'re empty.', fix: 'Write `OVER ()`, or `OVER (PARTITION BY … ORDER BY …)`.' }
				: null
	},
	{
		id: 'cte-brackets',
		code: '42601',
		match: /syntax error at or near "SELECT"/i,
		samples: ['WITH a AS SELECT 1 SELECT * FROM a'],
		build: (_, x) =>
			x.before.at(-1)?.up === 'AS' && ['WITH', 'RECURSIVE', ','].includes(x.before.at(-3)?.up ?? '')
				? { meaning: 'A CTE\'s query goes in brackets.', fix: 'Write `WITH name AS (SELECT …) SELECT … FROM name`.' }
				: null
	},
	{
		id: 'clause-order',
		code: '42601',
		match: /syntax error at or near "(\w+)"/,
		samples: [
			'SELECT id FROM orders ORDER BY id WHERE id = 1',
			'SELECT id FROM orders WHERE id = 1 ORDER BY id GROUP BY id',
			'SELECT COUNT(*) FROM orders LIMIT 1 ORDER BY 1'
		],
		build: ([, near], x) => {
			const up = near.toUpperCase();
			if (!(up in CLAUSE_ORDER) || !x.at) return null;
			// Clauses of this SELECT: same bracket depth, since its SELECT or the last UNION.
			let later: string | null = null;
			for (let i = x.before.length - 1; i >= 0; i--) {
				const t = x.before[i];
				if (t.depth < x.at.depth) break;
				if (t.depth > x.at.depth) continue;
				if (['SELECT', 'UNION', 'EXCEPT', 'INTERSECT'].includes(t.up)) break;
				if (t.up in CLAUSE_ORDER && x.before[i - 1]?.up !== 'WITHIN' && CLAUSE_ORDER[t.up] > CLAUSE_ORDER[up]) later = t.up;
			}
			if (!later) return null;
			const label = (w: string) => c(CLAUSE_LABEL[w] ?? w);
			return {
				meaning: `${label(up)} comes after ${label(later)} here, but a query's clauses go in a fixed order.`,
				fix: 'Use the order `SELECT … FROM … WHERE … GROUP BY … HAVING … ORDER BY … LIMIT`.'
			};
		}
	},
	{
		id: 'reserved-word',
		code: '42601',
		match: /syntax error at or near "(\w+)"/,
		samples: ['SELECT * FROM order', 'SELECT * FROM orders AS select', 'SELECT o.id FROM orders o JOIN group g ON true'],
		build: ([, near], x) => {
			const up = near.toUpperCase();
			const prev = x.before.at(-1)?.up;
			if (!RESERVED_NAMES.has(up) || !prev || !['FROM', 'JOIN', 'AS', '.', ','].includes(prev)) return null;
			if (prev === ',' && up in CLAUSE_ORDER) return null; // a trailing comma
			if (prev === 'FROM' && (up === 'SELECT' || up === 'WHERE')) return null; // FROM with nothing after it
			return {
				meaning: `${c(near.toLowerCase())} is a reserved word in SQL, so Postgres can't read it as a name here.`,
				fix: `Pick another name, or put it in double quotes: ${c(`"${near.toLowerCase()}"`)}.`
			};
		}
	},
	{
		id: 'keyword-typo',
		code: '42601',
		match: /syntax error at or near/,
		samples: ['SELEC id FROM orders', 'SELECT id FORM orders', 'SELECT id FROM orders WHRE id = 1', 'SELECT id FROM orders ORDR BY id'],
		build: (_, x) => {
			const known = new Set(x.tables.flatMap((t) => [t.name, ...t.columns.map((k) => k.name)]));
			for (const t of [x.at, x.before.at(-1)]) {
				if (!t || t.kind !== 'word' || t.text.length < 4 || ALL_KEYWORDS.has(t.up) || known.has(t.text.toLowerCase())) continue;
				const near = closest(t.up, KEYWORDS);
				if (near) return { meaning: `${c(t.text)} isn't a SQL keyword.`, fix: `Did you mean ${c(near)}?` };
			}
			return null;
		}
	},
	{
		id: 'missing-comma',
		code: '42601',
		match: /syntax error at or near "(\w+)"/,
		samples: ['SELECT id amount status FROM orders'],
		build: ([, near], x) => {
			const [a, b] = x.before.slice(-2);
			const name = (t: Token | undefined) => !!t && t.kind === 'word' && !ALL_KEYWORDS.has(t.up);
			if (!name(a) || !name(b) || !x.at || !name(x.at)) return null;
			return {
				meaning: `Postgres read ${c(b.text)} as a new name for ${c(a.text)} (an alias), so it didn't expect ${c(near)} next.`,
				fix: `Separate columns with commas: ${c(`${a.text}, ${b.text}, ${near}`)}.`
			};
		}
	},
	{
		id: 'close-bracket',
		code: '42601',
		match: /syntax error at or near "\)"/,
		samples: ['SELECT id) FROM orders', 'SELECT COUNT(*)) FROM orders'],
		build: (_, x) =>
			openBrackets(x.before) <= 0
				? { meaning: 'This `)` has no `(` to close.', fix: 'Remove it, or add the `(` it belongs to.' }
				: null
	},
	{
		id: 'open-bracket',
		code: '42601',
		match: /syntax error at or near "([^"]+)"/,
		samples: ['SELECT (id FROM orders', "SELECT id FROM orders WHERE status IN ('a', 'b' ORDER BY id"],
		build: ([, near], x) =>
			x.at && x.at.depth > 0 && (near.toUpperCase() in CLAUSE_ORDER || near === ';')
				? {
						meaning: `A bracket opened before ${c(near)} isn't closed.`,
						fix: 'Add the missing `)` where the bracketed part ends.'
					}
				: null
	},
	{
		id: 'end-of-input',
		code: '42601',
		match: /syntax error at end of input/,
		samples: [
			'SELECT * FROM orders WHERE',
			"SELECT id FROM orders WHERE status IN ('a', 'b'",
			'SELECT id FROM orders WHERE amount > 1 AND',
			'SELECT id FROM orders,'
		],
		build: (_, x) => {
			const tokens = tokenize(x.sql);
			const open = openBrackets(tokens);
			const last = tokens.at(-1);
			const fix =
				open > 0
					? `Close the bracket: there ${open === 1 ? 'is one more `(` than `)`' : `are ${open} more \`(\` than \`)\``}.`
					: last && (last.text === ',' || ALL_KEYWORDS.has(last.up))
						? `It ends with ${c(last.text)}: finish that part, or remove it.`
						: 'Look at the end of the query for something left unfinished.';
			return { meaning: 'The query stops before it is finished.', fix };
		}
	},
	{
		id: 'union-columns',
		code: '42601',
		match: /each (UNION|INTERSECT|EXCEPT) query must have the same number of columns/,
		samples: ['SELECT id FROM orders UNION SELECT id, amount FROM orders'],
		build: ([, op]) => ({
			meaning: `The queries joined by ${c(op)} return different numbers of columns.`,
			fix: 'List the same number of columns in each, in the same order; use `NULL` where one side has no value.'
		})
	},
	{
		id: 'subquery-columns',
		code: '42601',
		match: /subquery (has too many columns|must return only one column)/,
		samples: [
			'SELECT 1 FROM orders WHERE id IN (SELECT id, amount FROM orders)',
			'SELECT id FROM orders WHERE amount > (SELECT amount, id FROM orders LIMIT 1)'
		],
		build: () => ({
			meaning: 'A subquery compared with one value (with `IN`, `=` or `>`) has to return one column.',
			fix: 'Select only the column you are comparing with.'
		})
	},
	{
		id: 'syntax',
		code: '42601',
		match: /syntax error at or near "([^"]*)"/,
		samples: ['SELECT COUNT(DISTINCT *) FROM orders'],
		build: ([, near]) => ({
			meaning: `Postgres couldn't read the query from ${c(near)} on.`,
			fix: 'The slip is usually just before that point: a missing or extra comma, an unclosed bracket or a misspelt keyword.'
		})
	},

	// ---- Types: operators, functions, casts ----
	{
		id: 'operator-types',
		code: '42883',
		match: /operator does not exist: (.+?) ([^\w\s"]+) (.+)$/,
		samples: [
			'SELECT id FROM orders WHERE placed_at > NOW() - 7',
			'SELECT * FROM orders WHERE status = 5',
			"SELECT * FROM orders WHERE status LIKE 5",
			'SELECT status + 1 FROM orders',
			'SELECT * FROM orders WHERE placed_at > 5',
			'SELECT (1, 2) = 1'
		],
		build: ([, l, op, r]) => {
			const [a, b] = [typeName(l), typeName(r)];
			const opName = OPERATOR_NAMES[op] ?? op;
			const time = (t: string) => /^(timestamp|timestamptz|date|time)$/.test(t);
			const num = (t: string) => /^(integer|bigint|smallint|numeric|double precision|real)$/.test(t);
			const text = (t: string) => /^(text|varchar|character)$/.test(t);
			if (time(a) && num(b) && (op === '+' || op === '-')) {
				return {
					meaning: `A plain number can't be added to or taken from a ${c(a)}: Postgres doesn't know if it means days, hours or seconds.`,
					fix: `Use an interval: ${c(`${op} INTERVAL '7 days'`)}.`
				};
			}
			if ((text(a) && num(b)) || (num(a) && text(b))) {
				return /^[-+*/%^]$/.test(op)
					? {
							meaning: `${c(opName)} needs numbers, and one side is ${c('text')}.`,
							fix: 'Cast the text to a number first (`::numeric`); to join text, use `||`.'
						}
					: {
							meaning: `A ${c('text')} value can't be compared with a number using ${c(opName)}.`,
							fix: 'Put the value in quotes (`\'5\'`) to compare text, or cast the column to a number (`::int`).'
						};
			}
			if ((time(a) && num(b)) || (num(a) && time(b))) {
				return {
					meaning: `A ${c(time(a) ? a : b)} can't be compared with a number.`,
					fix: 'Compare it with a date or time: `\'2024-01-31\'::date`.'
				};
			}
			return {
				meaning: `There's no ${c(opName)} for ${c(a)} and ${c(b)}.`,
				fix: 'Cast one side so the types match, e.g. `::numeric`, `::date` or `::text`.'
			};
		}
	},
	{
		id: 'function-foreign',
		code: '42883',
		match: /function (?:pg_catalog\.)?(\w+)\(.*\) does not exist/,
		samples: [
			'SELECT DATEDIFF(order_date, order_date) FROM orders',
			'SELECT IFNULL(amount, 0) FROM orders',
			'SELECT GROUP_CONCAT(status) FROM orders',
			'SELECT LEN(status) FROM orders'
		],
		build: ([, name]) => {
			const fix = FOREIGN_FUNCTIONS[name.toLowerCase()];
			return fix ? { meaning: `Postgres has no ${c(name.toUpperCase())} (it comes from another database).`, fix } : null;
		}
	},
	{
		id: 'function-arguments',
		code: '42883',
		match: /function (?:pg_catalog\.)?(\w+)\((.*)\) does not exist/,
		samples: [
			'SELECT ROUND(AVG(amount)::double precision, 2) FROM orders',
			"SELECT DATE_TRUNC(placed_at, 'month') FROM orders",
			"SELECT DATE_PART(placed_at, 'year') FROM orders",
			'SELECT TO_CHAR(placed_at) FROM orders',
			"SELECT STRING_AGG(id, ',') FROM orders",
			'SELECT EXTRACT(YEAR FROM status) FROM orders',
			'SELECT LENGTH(amount) FROM orders',
			'SELECT NTILE() OVER (ORDER BY id) FROM orders'
		],
		build: ([, name, rawArgs]) => {
			const fn = lookupFunction(name);
			if (!fn) return null;
			const args = rawArgs.split(',').map((a) => typeName(a)).filter(Boolean);
			const lower = name.toLowerCase();
			if (lower === 'round' && args[0] === 'double precision' && args.length === 2) {
				return {
					meaning: '`ROUND(x, 2)` works on `numeric`, and this value is `double precision`.',
					fix: 'Cast it first: `ROUND(x::numeric, 2)`.'
				};
			}
			if ((lower === 'date_trunc' || lower === 'date_part') && args.length === 2 && args[0] !== 'text') {
				return {
					meaning: `${c(fn.name)} takes the unit first and the date second.`,
					fix: `Swap them: ${c(`${fn.name}('month', placed_at)`)}.`
				};
			}
			if (lower === 'to_char' && args.length === 1) {
				return { meaning: '`TO_CHAR` needs a format to write the value in.', fix: 'Add one: `TO_CHAR(placed_at, \'YYYY-MM\')`.' };
			}
			if (lower === 'string_agg' && args[0] !== 'text' && args.length === 2) {
				return { meaning: `${c('STRING_AGG')} joins text, and these values are ${c(args[0])}.`, fix: 'Cast them: `STRING_AGG(id::text, \',\')`.' };
			}
			if (lower === 'extract' && args.length === 2) {
				return {
					meaning: `${c('EXTRACT')} reads parts of a date, time or interval, and this value is ${c(args[1])}.`,
					fix: 'Cast it first: `EXTRACT(YEAR FROM col::date)`.'
				};
			}
			return {
				meaning: `${c(fn.name)} exists, but not for ${args.length ? `these argument types: ${args.map(c).join(', ')}` : 'no arguments'}.`,
				fix: `It takes ${c(`${fn.name}${fn.args}`)}; cast an argument (${c('::numeric')}, ${c('::text')}, ${c('::date')}) if its type is off.`
			};
		}
	},
	{
		id: 'function-unknown',
		code: '42883',
		match: /function (?:pg_catalog\.)?(\w+)\(.*\) does not exist/,
		samples: ['SELECT CONT(id) FROM orders', 'SELECT fooo(id) FROM orders'],
		build: ([, name]) => {
			const near = closest(name, FUNCTIONS.map((f) => f.name));
			return {
				meaning: `There's no function named ${c(name)}.`,
				fix: near ? `Did you mean ${c(near)}?` : 'Check the spelling; the editor suggests the functions it knows as you type.'
			};
		}
	},
	{
		id: 'branch-types',
		code: '42804',
		match: /(CASE|UNION|INTERSECT|EXCEPT|COALESCE|GREATEST|LEAST|VALUES) types (.+) and (.+) cannot be matched/,
		samples: [
			'SELECT CASE WHEN id > 1 THEN 1 ELSE true END FROM orders',
			'SELECT COALESCE(amount, true) FROM orders',
			'SELECT id FROM orders UNION SELECT true'
		],
		build: ([, what, a, b]) => {
			const where =
				what === 'CASE' ? 'branches of this `CASE`' : what === 'COALESCE' || what === 'GREATEST' || what === 'LEAST' ? `arguments of ${c(what)}` : `columns lined up by ${c(what)}`;
			return {
				meaning: `The ${where} have different types: ${c(typeName(a))} and ${c(typeName(b))}.`,
				fix: 'Give them one type: cast with `::text` or `::numeric`, or use the same kind of value in each.'
			};
		}
	},
	{
		id: 'not-boolean',
		code: '42804',
		match: /argument of (\w+(?:\/\w+)?) must be type boolean, not type (.+)/,
		samples: ['SELECT id FROM orders WHERE id', 'SELECT id FROM orders WHERE status'],
		build: ([, clause, type]) => ({
			meaning: `${c(clause)} needs a condition that is true or false, and this is a ${c(typeName(type))}.`,
			fix: 'Compare it with something: `WHERE amount > 0`, `WHERE status = \'paid\'`.'
		})
	},
	{
		id: 'bad-interval',
		code: '22007',
		match: /invalid input syntax for type (date|timestamp|timestamp with time zone|time|interval): "([^"]*)"/,
		samples: ["SELECT order_date - '1 week' FROM orders", "SELECT * FROM orders WHERE placed_at > 'jan'"],
		build: ([, type, value]) =>
			/^\s*-?\d+\s*(day|week|month|year|hour|minute|second)s?\s*$/i.test(value) && type !== 'interval'
				? {
						meaning: `${c(`'${value}'`)} is a length of time, but here Postgres expected a ${c(typeName(type))}.`,
						fix: `Mark it as an interval: ${c(`INTERVAL '${value}'`)}.`
					}
				: {
						meaning: `Postgres can't read ${c(`'${value}'`)} as a ${c(typeName(type))}.`,
						fix:
							type === 'interval'
								? 'Write it like `INTERVAL \'7 days\'` or `INTERVAL \'2 hours\'`.'
								: 'Write dates as `\'2024-01-31\'` (year-month-day) and times as `\'2024-01-31 14:30\'`.'
					}
	},
	{
		id: 'bad-value',
		code: '22P02',
		match: /invalid input syntax for type (\w+(?: \w+)?): "([^"]*)"/,
		samples: [
			"SELECT CASE WHEN id > 1 THEN 'x' ELSE 0 END FROM orders",
			"SELECT id FROM orders UNION SELECT 'a'",
			"SELECT * FROM orders WHERE id = '5x'"
		],
		build: ([, type, value], x) => ({
			meaning: `Postgres tried to read ${c(`'${value}'`)} as ${c(typeName(type))} and couldn't.`,
			fix: /\b(CASE|UNION|COALESCE)\b/i.test(x.sql)
				? 'Every branch of a CASE, COALESCE or UNION needs one type: make them all text (`0::text`) or all numbers.'
				: `Use a value that is a ${c(typeName(type))}, or compare it with a column of the same type.`
		})
	},
	{
		id: 'date-out-of-range',
		code: '22008',
		match: /(?:date\/time|date) field value out of range: "?([^"]+)"?/,
		samples: ["SELECT '2024-02-30'::date", "SELECT '2024-13-45'::date", 'SELECT make_date(2024, 2, 30)'],
		build: ([, value]) => ({
			meaning: `${c(value)} isn't a real date or time.`,
			fix: 'Check the month and the day; dates are written year-month-day: `\'2024-02-29\'`.'
		})
	},
	{
		id: 'number-out-of-range',
		code: '22003',
		match: /(\w+) out of range|numeric field overflow/,
		samples: ['SELECT 2147483647::int + 1'],
		build: () => ({
			meaning: 'A number got too big for its type.',
			fix: 'Cast to a bigger type before the arithmetic: `x::bigint * y` or `x::numeric * y`.'
		})
	},

	// ---- Windows, ORDER BY, DISTINCT ----
	{
		id: 'window-in-where',
		code: '42P20',
		match: /window functions are not allowed in (WHERE|GROUP BY|HAVING|JOIN conditions)/,
		samples: ['SELECT id FROM orders WHERE ROW_NUMBER() OVER () = 1', 'SELECT 1 FROM orders GROUP BY ROW_NUMBER() OVER ()'],
		build: ([, clause]) => ({
			meaning: `Window functions are worked out after ${c(clause)}, so ${c(clause)} can't use them.`,
			fix: 'Compute it in a subquery or CTE, then filter on it outside: `WITH r AS (SELECT …, ROW_NUMBER() OVER (…) AS rn FROM …) SELECT … FROM r WHERE rn = 1`.'
		})
	},
	{
		id: 'window-needs-over',
		code: '42809',
		match: /window function (\w+) requires an OVER clause/,
		samples: ['SELECT RANK() FROM orders', 'SELECT LAG(id) FROM orders'],
		build: ([, name]) => ({
			meaning: `${c(name.toUpperCase())} is a window function, so it needs ${c('OVER')} to say which rows it looks across.`,
			fix: `Add ${c('OVER (ORDER BY …)')}, with ${c('PARTITION BY …')} inside to start again for each group.`
		})
	},
	{
		id: 'not-window',
		code: '42809',
		match: /OVER specified, but (\w+) is not a window function nor an aggregate function/,
		samples: ['SELECT UPPER(status) OVER () FROM orders'],
		build: ([, name]) => ({
			meaning: `${c(name.toUpperCase())} works on one row at a time, so it can't take ${c('OVER')}.`,
			fix: 'Remove `OVER (…)`, or use a window or aggregate function such as `SUM`, `LAG` or `ROW_NUMBER`.'
		})
	},
	{
		id: 'any-needs-array',
		code: '42809',
		match: /op ANY\/ALL \(array\) requires array on right side/,
		samples: ['SELECT id FROM orders WHERE id = ANY(1)'],
		build: () => ({
			meaning: '`ANY (…)` and `ALL (…)` need an array or a subquery.',
			fix: 'For a list of values use `IN (1, 2)`, or write an array: `= ANY(ARRAY[1, 2])`.'
		})
	},
	{
		id: 'distinct-order-by',
		code: '42P10',
		match: /for SELECT DISTINCT, ORDER BY expressions must appear in select list/,
		samples: ['SELECT DISTINCT customer_id FROM orders ORDER BY amount'],
		build: () => ({
			meaning: 'With DISTINCT, duplicates are removed first, so ORDER BY can only use what the SELECT list shows.',
			fix: 'Add the column to SELECT, or use GROUP BY and order by an aggregate: `ORDER BY MAX(amount)`.'
		})
	},
	{
		id: 'distinct-on-order',
		code: '42P10',
		match: /SELECT DISTINCT ON expressions must match initial ORDER BY expressions/,
		samples: ['SELECT DISTINCT ON (customer_id) id FROM orders ORDER BY id'],
		build: () => ({
			meaning: 'DISTINCT ON keeps the first row of each group, so ORDER BY has to start with the same columns.',
			fix: 'Start ORDER BY with the DISTINCT ON columns, then the one that picks the row: `ORDER BY customer_id, placed_at DESC`.'
		})
	},
	{
		id: 'position-not-in-list',
		code: '42P10',
		match: /(ORDER|GROUP) BY position (\d+) is not in select list/,
		samples: ['SELECT id FROM orders ORDER BY 5', 'SELECT 1 GROUP BY 2'],
		build: ([, clause, n]) => ({
			meaning: `${c(`${clause} BY ${n}`)} means the ${ordinal(Number(n))} column of the SELECT list, and it has fewer.`,
			fix: 'Use a column name, or a number no bigger than the count of SELECT columns.'
		})
	},
	{
		id: 'recursive-shape',
		code: '42P19',
		match: /recursive query "(\w+)" does not have the form|recursive reference to query "(\w+)" must not appear within its non-recursive term/,
		samples: [
			'WITH RECURSIVE r(n) AS (SELECT n + 1 FROM r) SELECT * FROM r',
			'WITH RECURSIVE r(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM r WHERE n < 3 UNION ALL SELECT n FROM r) SELECT * FROM r'
		],
		build: () => ({
			meaning: 'A recursive CTE is a starting query, then `UNION ALL`, then one query that reads the CTE itself.',
			fix: 'Write `WITH RECURSIVE r AS (SELECT … start … UNION ALL SELECT … FROM r WHERE … stop …)`; only the part after UNION may read `r`.'
		})
	},

	// ---- Errors while running (no position in the editor) ----
	{
		id: 'subquery-rows',
		code: '21000',
		match: /more than one row returned by a subquery used as an expression/,
		samples: ['SELECT id FROM orders WHERE id = (SELECT id FROM orders)'],
		build: () => ({
			meaning: 'A subquery used as a single value returned more than one row.',
			fix: 'Use `IN (subquery)` to match any of them, or make it return one row: an aggregate, or `ORDER BY … LIMIT 1`.'
		})
	},
	{
		id: 'division-by-zero',
		code: '22012',
		match: /division by zero/,
		samples: ['SELECT amount / (amount - amount) FROM orders'],
		build: () => ({
			meaning: 'A row divides by zero.',
			fix: 'Wrap the divisor in `NULLIF(x, 0)` so those rows give NULL, or filter them out first.'
		})
	},
	{
		id: 'bad-regex',
		code: '2201B',
		match: /invalid regular expression: (.+)/,
		samples: ["SELECT id FROM orders WHERE status ~ '('"],
		build: ([, detail]) => ({
			meaning: `The pattern isn't a valid regular expression (${detail}).`,
			fix: 'Put a backslash before special characters such as `(`, `.`, `[` and `+`, or use `LIKE` for simple patterns.'
		})
	}
];

function ordinal(n: number): string {
	const s = n % 100 >= 11 && n % 100 <= 13 ? 'th' : (['th', 'st', 'nd', 'rd'][n % 10] ?? 'th');
	return `${n}${s}`;
}

/**
 * The help for one error, or null when the catalogue has nothing for it. `position` is a 1-based
 * offset into `ctx.sql` (the SQL that ran), as Postgres reports it.
 */
export function explainError(err: ErrorInput, ctx: ErrorContext = {}): ErrorHelp | null {
	if (!err.code) return null;
	const sql = ctx.sql ?? '';
	const tokens = tokenize(sql);
	const pos = err.position ?? null;
	let at: Token | null = null;
	const before: Token[] = [];
	if (pos !== null) {
		for (const t of tokens) {
			if (t.from < pos - 1) before.push(t);
			else {
				at = t;
				break;
			}
		}
	}
	const x: Ctx = { sql, tables: ctx.tables ?? [], position: pos, at, before };
	for (const rule of RULES) {
		if (rule.code !== err.code) continue;
		const m = rule.match.exec(err.message);
		if (!m) continue;
		const help = rule.build(m, x);
		if (help) return { id: rule.id, ...help };
	}
	return null;
}

/** Splits help text into plain and code parts (the backtick spans), for rendering. */
export function codeParts(text: string): { code: boolean; text: string }[] {
	return text
		.split('`')
		.map((t, i) => ({ code: i % 2 === 1, text: t }))
		.filter((p) => p.text !== '');
}

/** The help as plain text (backticks removed), for screen readers and the lint panel. */
export const plainHelp = (h: Help) => `${h.meaning} ${h.fix}`.replace(/`/g, '');

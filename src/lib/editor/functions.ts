/**
 * The PostgreSQL functions the editor knows by name: completions with their signature and
 * argument placeholders to Tab through, and hover help. Interview SQL, not the whole manual:
 * aggregates, window functions, dates, strings, numbers, NULL handling, casts.
 */

export interface PgFunction {
	name: string;
	/** Argument list as shown, without the name: `(field, source)`. */
	args: string;
	returns: string;
	doc: string;
	/** Argument placeholders for the snippet; empty for none. Defaults to `args` split on commas. */
	snippet?: string[];
	/** Appended after the call, e.g. ` OVER ()` for window-only functions. */
	after?: string;
	kind: 'aggregate' | 'window' | 'date' | 'string' | 'math' | 'null' | 'cast' | 'array' | 'json';
}

const f = (
	kind: PgFunction['kind'],
	name: string,
	args: string,
	returns: string,
	doc: string,
	extra: Partial<PgFunction> = {}
): PgFunction => ({ kind, name, args, returns, doc, ...extra });

export const FUNCTIONS: PgFunction[] = [
	// ---- Aggregates ----
	f('aggregate', 'COUNT', '(expression | *)', 'bigint', 'Number of rows, or of non-NULL values of the expression.', { snippet: ['*'] }),
	f('aggregate', 'SUM', '(expression)', 'numeric', 'Sum of the non-NULL values; NULL when there are none.'),
	f('aggregate', 'AVG', '(expression)', 'numeric', 'Average of the non-NULL values; NULL when there are none.'),
	f('aggregate', 'MIN', '(expression)', 'same as input', 'Smallest non-NULL value.'),
	f('aggregate', 'MAX', '(expression)', 'same as input', 'Largest non-NULL value.'),
	f('aggregate', 'STRING_AGG', '(expression, delimiter)', 'text', 'Joins the non-NULL values into one string. Add ORDER BY inside the call to fix the order.'),
	f('aggregate', 'ARRAY_AGG', '(expression)', 'array', 'Collects the values (NULLs included) into an array.'),
	f('aggregate', 'BOOL_AND', '(condition)', 'boolean', 'True when every non-NULL value is true.'),
	f('aggregate', 'BOOL_OR', '(condition)', 'boolean', 'True when at least one value is true.'),
	f('aggregate', 'PERCENTILE_CONT', '(fraction)', 'double precision', 'Interpolated percentile; use WITHIN GROUP (ORDER BY x). 0.5 is the median.', { after: ' WITHIN GROUP (ORDER BY ${expression})' }),
	f('aggregate', 'PERCENTILE_DISC', '(fraction)', 'same as input', 'First value whose position reaches the fraction; use WITHIN GROUP (ORDER BY x).', { after: ' WITHIN GROUP (ORDER BY ${expression})' }),
	f('aggregate', 'MODE', '()', 'same as input', 'Most frequent value; use WITHIN GROUP (ORDER BY x).', { after: ' WITHIN GROUP (ORDER BY ${expression})' }),
	f('aggregate', 'STDDEV', '(expression)', 'numeric', 'Sample standard deviation.'),
	f('aggregate', 'VARIANCE', '(expression)', 'numeric', 'Sample variance.'),

	// ---- Window functions ----
	f('window', 'ROW_NUMBER', '()', 'bigint', 'Numbers rows 1, 2, 3… within the partition; ties get different numbers.', { after: ' OVER (${})' }),
	f('window', 'RANK', '()', 'bigint', 'Rank with gaps: ties share a rank and the next rank is skipped (1, 1, 3).', { after: ' OVER (${})' }),
	f('window', 'DENSE_RANK', '()', 'bigint', 'Rank without gaps: ties share a rank and the next is one more (1, 1, 2).', { after: ' OVER (${})' }),
	f('window', 'NTILE', '(buckets)', 'integer', 'Splits the partition into this many groups, as evenly as possible.', { after: ' OVER (${})' }),
	f('window', 'PERCENT_RANK', '()', 'double precision', 'Relative rank: (rank − 1) / (rows − 1), from 0 to 1.', { after: ' OVER (${})' }),
	f('window', 'CUME_DIST', '()', 'double precision', 'Fraction of rows at or before this one, from above 0 to 1.', { after: ' OVER (${})' }),
	f('window', 'LAG', '(value, offset, default)', 'same as value', 'The value from an earlier row in the partition (offset 1 by default); NULL or the default before the first.', { snippet: ['value'], after: ' OVER (${})' }),
	f('window', 'LEAD', '(value, offset, default)', 'same as value', 'The value from a later row in the partition (offset 1 by default); NULL or the default after the last.', { snippet: ['value'], after: ' OVER (${})' }),
	f('window', 'FIRST_VALUE', '(value)', 'same as value', 'The value in the first row of the window frame.', { after: ' OVER (${})' }),
	f('window', 'LAST_VALUE', '(value)', 'same as value', 'The value in the last row of the window frame. The default frame ends at the current row, so set the frame.', { after: ' OVER (${})' }),
	f('window', 'NTH_VALUE', '(value, n)', 'same as value', 'The value in the n-th row of the window frame.', { after: ' OVER (${})' }),

	// ---- Dates and times ----
	f('date', 'NOW', '()', 'timestamptz', 'The current date and time (start of the transaction).'),
	f('date', 'CURRENT_DATE', '', 'date', 'Today’s date. Written without parentheses.'),
	f('date', 'DATE_TRUNC', '(field, source)', 'timestamp', "Cuts a timestamp down to the start of its 'day', 'week', 'month', 'year', …", { snippet: ["'month'", 'source'] }),
	f('date', 'DATE_PART', '(field, source)', 'double precision', "One part of a date or time: 'year', 'month', 'dow', 'epoch', …", { snippet: ["'year'", 'source'] }),
	f('date', 'EXTRACT', '(field FROM source)', 'numeric', 'One part of a date or time: YEAR, MONTH, DAY, DOW (0 = Sunday), EPOCH, …', { snippet: ['YEAR FROM source'] }),
	f('date', 'AGE', '(later, earlier)', 'interval', 'The interval between two timestamps in years, months and days.'),
	f('date', 'MAKE_DATE', '(year, month, day)', 'date', 'A date from its parts.'),
	f('date', 'TO_CHAR', '(value, format)', 'text', "Formats a date or number as text, e.g. TO_CHAR(d, 'YYYY-MM').", { snippet: ['value', "'YYYY-MM-DD'"] }),
	f('date', 'TO_DATE', '(text, format)', 'date', "Parses text into a date, e.g. TO_DATE('05/12/2026', 'DD/MM/YYYY')."),
	f('date', 'GENERATE_SERIES', '(start, stop, step)', 'set of rows', "One row per value from start to stop: numbers, or dates with a step like INTERVAL '1 day'."),

	// ---- Strings ----
	f('string', 'LENGTH', '(text)', 'integer', 'Number of characters.'),
	f('string', 'LOWER', '(text)', 'text', 'Converts to lower case.'),
	f('string', 'UPPER', '(text)', 'text', 'Converts to upper case.'),
	f('string', 'TRIM', '(text)', 'text', 'Removes spaces from both ends (or other characters: TRIM(BOTH x FROM s)).'),
	f('string', 'LTRIM', '(text)', 'text', 'Removes spaces from the start.'),
	f('string', 'RTRIM', '(text)', 'text', 'Removes spaces from the end.'),
	f('string', 'SUBSTRING', '(text FROM start FOR count)', 'text', 'Part of a string; positions start at 1.', { snippet: ['text FROM 1 FOR 3'] }),
	f('string', 'LEFT', '(text, n)', 'text', 'The first n characters.'),
	f('string', 'RIGHT', '(text, n)', 'text', 'The last n characters.'),
	f('string', 'POSITION', '(substring IN text)', 'integer', 'Where the substring starts (1-based); 0 when absent.', { snippet: ["'x' IN text"] }),
	f('string', 'STRPOS', '(text, substring)', 'integer', 'Where the substring starts (1-based); 0 when absent.'),
	f('string', 'REPLACE', '(text, from, to)', 'text', 'Replaces every occurrence of one string with another.'),
	f('string', 'CONCAT', '(value, …)', 'text', 'Joins values as text, skipping NULLs (unlike ||, which gives NULL).', { snippet: ['a', 'b'] }),
	f('string', 'CONCAT_WS', '(separator, value, …)', 'text', 'Joins values with a separator, skipping NULLs.', { snippet: ["', '", 'a', 'b'] }),
	f('string', 'SPLIT_PART', '(text, delimiter, n)', 'text', 'The n-th field after splitting on the delimiter (1-based).'),
	f('string', 'INITCAP', '(text)', 'text', 'Capitalises the first letter of each word.'),
	f('string', 'LPAD', '(text, length, fill)', 'text', 'Pads on the left to the given length.'),
	f('string', 'REGEXP_REPLACE', '(text, pattern, replacement, flags)', 'text', "Replaces regex matches; pass 'g' to replace all.", { snippet: ['text', "'pattern'", "''", "'g'"] }),
	f('string', 'REGEXP_MATCH', '(text, pattern)', 'text[]', 'The first regex match, as an array of captured groups.'),

	// ---- Numbers ----
	f('math', 'ROUND', '(value, places)', 'numeric', 'Rounds half away from zero to the given decimal places (0 by default).'),
	f('math', 'CEIL', '(value)', 'numeric', 'Smallest integer not less than the value.'),
	f('math', 'FLOOR', '(value)', 'numeric', 'Largest integer not greater than the value.'),
	f('math', 'TRUNC', '(value, places)', 'numeric', 'Cuts off decimals without rounding.'),
	f('math', 'ABS', '(value)', 'same as input', 'Absolute value.'),
	f('math', 'MOD', '(a, b)', 'same as input', 'Remainder of a / b (also written a % b).'),
	f('math', 'POWER', '(base, exponent)', 'numeric', 'base raised to exponent.'),
	f('math', 'SQRT', '(value)', 'double precision', 'Square root.'),
	f('math', 'GREATEST', '(value, …)', 'same as input', 'The largest of its arguments, ignoring NULLs.', { snippet: ['a', 'b'] }),
	f('math', 'LEAST', '(value, …)', 'same as input', 'The smallest of its arguments, ignoring NULLs.', { snippet: ['a', 'b'] }),

	// ---- NULLs and conditionals ----
	f('null', 'COALESCE', '(value, …)', 'same as input', 'The first argument that is not NULL.', { snippet: ['value', '0'] }),
	f('null', 'NULLIF', '(a, b)', 'same as a', 'NULL when a = b, else a. NULLIF(x, 0) avoids division by zero.', { snippet: ['value', '0'] }),

	// ---- Casts, arrays, JSON ----
	f('cast', 'CAST', '(value AS type)', 'type', 'Converts a value to another type (also written value::type).', { snippet: ['value AS numeric'] }),
	f('array', 'UNNEST', '(array)', 'set of rows', 'One row per array element.'),
	f('array', 'ARRAY_LENGTH', '(array, dimension)', 'integer', 'Number of elements in the given dimension (1 for a plain list).', { snippet: ['array', '1'] }),
	f('json', 'JSONB_EXTRACT_PATH_TEXT', '(json, key, …)', 'text', "The value at a path, as text. The same as json #>> '{key, …}'; for one key, json ->> 'key'.", { snippet: ['json', "'key'"] }),
	f('json', 'JSONB_ARRAY_ELEMENTS', '(json_array)', 'set of jsonb', "One row per element of a JSON array, each still jsonb (read fields with ->> 'key'). Use in FROM, often as CROSS JOIN LATERAL."),
	f('json', 'JSONB_ARRAY_ELEMENTS_TEXT', '(json_array)', 'set of text', 'One row per element of a JSON array of scalars, as text.'),
	f('json', 'JSONB_ARRAY_LENGTH', '(json_array)', 'integer', 'Number of elements in a JSON array.'),
	f('json', 'JSONB_TYPEOF', '(json)', 'text', "The JSON type of a value: 'object', 'array', 'string', 'number', 'boolean' or 'null' (a JSON null, not SQL NULL)."),
	f('json', 'JSONB_OBJECT_KEYS', '(json_object)', 'set of text', 'One row per top-level key of a JSON object.'),
	f('json', 'JSONB_EACH_TEXT', '(json_object)', 'set of (key, value)', 'One row per top-level key with its value as text.'),
	f('json', 'JSONB_AGG', '(expression)', 'jsonb', 'Collects the values into a JSON array.'),
	f('json', 'JSON_BUILD_OBJECT', '(key, value, …)', 'json', 'Builds a JSON object from key/value pairs.')
];

const byName = new Map(FUNCTIONS.map((fn) => [fn.name.toLowerCase(), fn]));

export const lookupFunction = (name: string): PgFunction | undefined => byName.get(name.toLowerCase());

/**
 * The snippet CodeMirror inserts, fields numbered in order so Tab visits them left to right:
 * `DATE_TRUNC(${1:'month'}, ${2:source})`. (An unnumbered `${0}` would be read as field 0.)
 */
export function snippetFor(fn: PgFunction): string {
	if (!fn.args) return fn.name; // CURRENT_DATE
	const parts =
		fn.snippet ??
		fn.args
			.replace(/^\(|\)$/g, '')
			.split(',')
			.map((s) => s.trim())
			.filter((s) => s && s !== '…');
	let n = 0;
	const field = (text: string) => `\${${++n}${text ? `:${text.replace(/[{}]/g, '')}` : ''}}`;
	const body = parts.map(field).join(', ');
	const after = (fn.after ?? '').replace(/\$\{([^}]*)\}/g, (_, t: string) => field(t));
	return `${fn.name}(${body})${after}`;
}

export const signature = (fn: PgFunction) => `${fn.name}${fn.args} → ${fn.returns}`;

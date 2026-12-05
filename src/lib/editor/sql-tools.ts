/**
 * Editor extensions for SQL beyond lang-sql: function completions with Tab-through arguments,
 * hover help for tables, columns and functions, and formatting.
 */
import { snippetCompletion, type Completion, type CompletionContext, type CompletionResult } from '@codemirror/autocomplete';
import { syntaxTree } from '@codemirror/language';
import type { EditorState } from '@codemirror/state';
import { hoverTooltip } from '@codemirror/view';
import type { TableInfo } from '#lib/problems/types.js';
import { FUNCTIONS, lookupFunction, signature, snippetFor } from './functions';

/** True after `x.`: there only lang-sql's schema source (columns of that table) applies. */
export function afterDot(ctx: CompletionContext): boolean {
	const word = ctx.matchBefore(/[\w$]*/);
	return ctx.state.sliceDoc((word?.from ?? ctx.pos) - 1, word?.from ?? ctx.pos) === '.';
}

const inStringOrComment = (ctx: CompletionContext) => {
	const node = syntaxTree(ctx.state).resolveInner(ctx.pos, -1);
	return /String|Comment/.test(node.name);
};

const FUNCTION_OPTIONS: Completion[] = FUNCTIONS.map((fn) =>
	snippetCompletion(snippetFor(fn), {
		label: fn.name,
		type: 'function',
		detail: `${fn.args} → ${fn.returns}`,
		info: fn.doc,
		boost: 1
	})
);
export const FUNCTION_NAMES = new Set(FUNCTIONS.map((fn) => fn.name.toLowerCase()));

/** Built-in functions, upper case like the keyword completions, with argument placeholders. */
export function functionSource(ctx: CompletionContext): CompletionResult | null {
	const word = ctx.matchBefore(/[\w$]+/);
	if (!word || (word.from === word.to && !ctx.explicit)) return null;
	if (afterDot(ctx) || inStringOrComment(ctx)) return null;
	return { from: word.from, options: FUNCTION_OPTIONS, validFor: /^[\w$]*$/ };
}

/** Drops keyword options that are also functions (the function entry carries the signature). */
export function withoutFunctionKeywords(
	source: (ctx: CompletionContext) => CompletionResult | null | Promise<CompletionResult | null>
) {
	return async (ctx: CompletionContext) => {
		if (afterDot(ctx)) return null;
		const r = await source(ctx);
		return r && { ...r, options: r.options.filter((o) => !FUNCTION_NAMES.has(o.label.toLowerCase())) };
	};
}

// ---- Hover ----

export interface HoverInfo {
	title: string;
	body: string;
	kind: 'table' | 'column' | 'function';
}

/**
 * What the word at `pos` is: a table, a column (narrowed to one table after `table.` when the
 * prefix names a table), or a built-in function. Null inside strings and comments.
 */
export function describeAt(state: EditorState, pos: number, tables: TableInfo[]): HoverInfo | null {
	const node = syntaxTree(state).resolveInner(pos, 1);
	if (/String|Comment/.test(node.name)) return null;
	const range = state.wordAt(pos);
	if (!range) return null;
	const word = state.sliceDoc(range.from, range.to);
	const lower = word.toLowerCase();

	const table = tables.find((t) => t.name === lower);
	const before = state.sliceDoc(Math.max(0, range.from - 64), range.from);
	const qualifier = /([\w$]+)\.$/.exec(before)?.[1]?.toLowerCase();
	if (table && !qualifier) {
		const cols = table.columns.map((c) => c.name).join(', ');
		return { kind: 'table', title: `table ${table.name}`, body: `${table.columns.length} columns: ${cols}` };
	}

	const owners = tables.filter((t) => t.columns.some((c) => c.name === lower));
	if (owners.length) {
		const narrowed = qualifier ? owners.filter((t) => t.name === qualifier) : [];
		const list = narrowed.length ? narrowed : owners;
		const lines = list.map((t) => {
			const c = t.columns.find((x) => x.name === lower)!;
			const keys = [c.pk && 'primary key', c.ref && `→ ${c.ref}`].filter(Boolean).join(', ');
			return `${t.name}.${c.name}  ${c.type}${keys ? `  (${keys})` : ''}`;
		});
		return { kind: 'column', title: `column ${lower}`, body: lines.join('\n') };
	}

	const fn = lookupFunction(lower);
	if (fn) return { kind: 'function', title: signature(fn), body: fn.doc };
	return null;
}

export function sqlHover(tables: TableInfo[]) {
	return hoverTooltip(
		(view, pos) => {
			const info = describeAt(view.state, pos, tables);
			const range = info && view.state.wordAt(pos);
			if (!info || !range) return null;
			return {
				pos: range.from,
				end: range.to,
				above: true,
				create() {
					const dom = document.createElement('div');
					dom.className = `cm-sqlHover cm-sqlHover--${info.kind}`;
					const title = dom.appendChild(document.createElement('div'));
					title.className = 'cm-sqlHover-title';
					title.textContent = info.title;
					const body = dom.appendChild(document.createElement('div'));
					body.className = 'cm-sqlHover-body';
					body.textContent = info.body;
					return { dom };
				}
			};
		},
		{ hoverTime: 350 }
	);
}

// ---- Formatting ----

export class FormatError extends Error {}

/**
 * PostgreSQL formatting with upper-case keywords and functions. The formatter is loaded on
 * first use (it is large and most visits never format).
 */
export async function formatSql(sql: string): Promise<string> {
	const { format } = await import('sql-formatter');
	try {
		const out = format(sql, {
			language: 'postgresql',
			keywordCase: 'upper',
			functionCase: 'upper',
			dataTypeCase: 'upper',
			tabWidth: 4
		});
		return out;
	} catch (e) {
		const m = /line (\d+) column (\d+)/.exec((e as Error).message);
		throw new FormatError(
			m
				? `Couldn't format: the SQL doesn't parse near line ${m[1]}, column ${m[2]}. Fix it (Run shows the error) and try again.`
				: "Couldn't format this SQL. Fix any syntax errors (Run shows them) and try again."
		);
	}
}

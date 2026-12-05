import { describe, expect, it } from 'vitest';
import { CompletionContext } from '@codemirror/autocomplete';
import { PostgreSQL } from '@codemirror/lang-sql';
import { EditorState } from '@codemirror/state';
import type { TableInfo } from '#lib/problems/types.js';
import { FUNCTIONS, lookupFunction, snippetFor } from './functions';
import { SHORTCUTS, keyLabel } from './shortcuts';
import { FormatError, describeAt, formatSql, functionSource, withoutFunctionKeywords } from './sql-tools';

const tables: TableInfo[] = [
	{
		name: 'orders',
		columns: [
			{ name: 'order_id', type: 'integer', pk: true },
			{ name: 'customer_id', type: 'integer', ref: 'customers.customer_id' },
			{ name: 'amount', type: 'numeric(10,2)' }
		]
	},
	{
		name: 'customers',
		columns: [
			{ name: 'customer_id', type: 'integer', pk: true },
			{ name: 'name', type: 'text' }
		]
	}
];
const state = (doc: string) => EditorState.create({ doc, extensions: [PostgreSQL.language] });
const at = (doc: string, word: string, nth = 0) => {
	let i = -1;
	for (let k = 0; k <= nth; k++) i = doc.indexOf(word, i + 1);
	return describeAt(state(doc), i + 1, tables);
};

describe('hover help', () => {
	const sql = "SELECT o.customer_id, SUM(amount) FROM orders o JOIN customers c USING (customer_id) WHERE c.name <> 'orders' -- amount";
	it('names tables with their columns', () => {
		expect(at(sql, 'orders')).toMatchObject({ kind: 'table', title: 'table orders' });
		expect(at(sql, 'orders')!.body).toContain('order_id, customer_id, amount');
	});
	it('describes columns, narrowed by a table prefix when it names the table', () => {
		const any = at(sql, 'customer_id', 1)!;
		expect(any.kind).toBe('column');
		expect(any.body.split('\n')).toHaveLength(2);
		expect(any.body).toContain('orders.customer_id  integer  (→ customers.customer_id)');
		expect(at('SELECT customers.customer_id FROM customers', 'customer_id')!.body).toBe(
			'customers.customer_id  integer  (primary key)'
		);
	});
	it('gives a function’s signature and description', () => {
		expect(at(sql, 'SUM')).toMatchObject({ kind: 'function', title: 'SUM(expression) → numeric' });
	});
	it('says nothing inside strings, comments, or for unknown words', () => {
		expect(at(sql, 'orders', 1)).toBeNull(); // 'orders' string
		expect(at(sql, 'amount', 1)).toBeNull(); // comment
		expect(at(sql, 'JOIN')).toBeNull();
	});
});

describe('function completions', () => {
	const complete = (doc: string, explicit = false) =>
		functionSource(new CompletionContext(state(doc), doc.length, explicit));

	it('offer functions with signatures and Tab-through placeholders', () => {
		const r = complete('SELECT date_tr')!;
		const opt = r.options.find((o) => o.label === 'DATE_TRUNC')!;
		expect(opt.detail).toBe('(field, source) → timestamp');
		expect(snippetFor(lookupFunction('date_trunc')!)).toBe("DATE_TRUNC(${1:'month'}, ${2:source})");
		expect(snippetFor(lookupFunction('row_number')!)).toBe('ROW_NUMBER() OVER (${1})');
		expect(snippetFor(lookupFunction('current_date')!)).toBe('CURRENT_DATE');
		expect(snippetFor(lookupFunction('lag')!)).toBe('LAG(${1:value}) OVER (${2})');
		expect(snippetFor(lookupFunction('coalesce')!)).toBe('COALESCE(${1:value}, ${2:0})');
	});
	it('stay quiet after a dot and inside strings', () => {
		expect(complete('SELECT o.su')).toBeNull();
		expect(complete("SELECT 'su")).toBeNull();
	});
	it('are not repeated as plain keywords', async () => {
		const keywords = (ctx: CompletionContext) => ({
			from: ctx.pos,
			options: [{ label: 'SUM' }, { label: 'SELECT' }, { label: 'COALESCE' }]
		});
		const doc = 'SELECT s';
		const r = await withoutFunctionKeywords(keywords)(new CompletionContext(state(doc), doc.length, false));
		expect(r!.options.map((o) => o.label)).toEqual(['SELECT']);
	});
	it('have unique names and a description each', () => {
		const names = FUNCTIONS.map((fn) => fn.name);
		expect(new Set(names).size).toBe(names.length);
		for (const fn of FUNCTIONS) expect(fn.doc.length).toBeGreaterThan(10);
	});
});

describe('formatSql', () => {
	it('formats PostgreSQL with upper-case keywords and functions', async () => {
		const out = await formatSql("select a, sum(b) from t where c = 'x' group by a");
		expect(out).toBe("SELECT\n    a,\n    SUM(b)\nFROM\n    t\nWHERE\n    c = 'x'\nGROUP BY\n    a");
	});
	it('explains where it could not parse', async () => {
		await expect(formatSql('select (')).rejects.toBeInstanceOf(FormatError);
		await expect(formatSql('select (')).rejects.toThrow(/line 1, column/);
	});
});

describe('shortcut labels', () => {
	it('use symbols on macOS and words elsewhere', () => {
		expect(keyLabel('Mod-Shift-Enter', true)).toBe('⌘⇧↵');
		expect(keyLabel('Mod-Shift-Enter', false)).toBe('Ctrl+Shift+↵');
		expect(keyLabel('Shift-Alt-f', true)).toBe('⇧⌥F');
		expect(keyLabel('Alt-click', false)).toBe('Alt click');
		expect(keyLabel('Escape Tab', true)).toBe('Esc Tab');
		expect(keyLabel('Mod-Alt-ArrowUp', false)).toBe('Ctrl+Alt+↑');
	});
	it('list Run and Submit first', () => {
		expect(SHORTCUTS[0].items.map((i) => i.keys[0])).toEqual(['Mod-Enter', 'Mod-Shift-Enter']);
	});
});

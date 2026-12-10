import { describe, expect, it } from 'vitest';
import { PostgreSQL } from '@codemirror/lang-sql';
import { ensureSyntaxTree } from '@codemirror/language';
import { EditorState } from '@codemirror/state';
import { BRACKET_COLOURS, bracketDepths } from './brackets';

function depths(doc: string): string {
	const state = EditorState.create({ doc, extensions: [PostgreSQL.language] });
	ensureSyntaxTree(state, doc.length, 1000);
	// Each matched bracket shown as its character followed by its depth: "(0(1)1)0".
	return bracketDepths(state)
		.map((b) => doc[b.from] + b.depth)
		.join('');
}

describe('coloured brackets', () => {
	it('numbers pairs by nesting depth', () => {
		expect(depths('SELECT f(g(h(1)), 2)')).toBe('(0(1(2)2)1)0');
		expect(depths('SELECT (1) + (2)')).toBe('(0)0(0)0');
	});

	it('pairs square brackets and parentheses separately', () => {
		expect(depths('SELECT f(a[1])')).toBe('(0[1]1)0');
	});

	it('ignores brackets inside strings and comments', () => {
		expect(depths("SELECT f(')(') -- (\n/* [ */ FROM t")).toBe('(0)0');
		expect(depths(`SELECT '{"a":[1]}'::jsonb`)).toBe('');
	});

	it('skips unmatched brackets and keeps the rest right', () => {
		expect(depths('SELECT f((1)')).toBe('(1)1');
		expect(depths('SELECT (1))')).toBe('(0)0');
		expect(depths('SELECT (1]')).toBe('');
	});

	it('a nested subquery several levels deep cycles the colours', () => {
		const doc = 'SELECT * FROM (SELECT * FROM (SELECT * FROM (SELECT max(x) FROM t) a) b) c';
		const d = depths(doc);
		expect(d).toBe('(0(1(2(3)3)2)1)0');
		expect(BRACKET_COLOURS).toBe(3); // depth 3 takes the first colour again
	});
});

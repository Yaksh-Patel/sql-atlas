import { describe, expect, it } from 'vitest';
import { codeShape, ghostLines } from './ghost';

describe('ghostLines', () => {
	it('gives one line per ~64 characters, the last as long as what is left', () => {
		expect(ghostLines('x'.repeat(30))).toEqual([47]);
		expect(ghostLines('x'.repeat(10))).toEqual([28]); // never a sliver
		const two = ghostLines('x'.repeat(100));
		expect(two).toHaveLength(2);
		expect(two[1]).toBe(Math.round((36 / 64) * 100));
	});
	it('caps the lines, and then the last one reads as a full line', () => {
		const long = ghostLines('x'.repeat(1000));
		expect(long).toHaveLength(4);
		expect(long[3]).toBe(88);
	});
});

describe('codeShape', () => {
	const sql = 'SELECT a,\n       COUNT(*) AS n\nFROM t\n\nGROUP BY a;';
	it('keeps indents, word lengths and which words are keywords, never the text', () => {
		const shape = codeShape(sql, 0);
		expect(shape).toHaveLength(4);
		expect(shape[0]).toEqual({ indent: 0, words: [{ ch: 6, kw: true }, { ch: 2, kw: false }] });
		expect(shape[1].indent).toBe(7);
		expect(shape[1].words.map((w) => w.kw)).toEqual([false, true, false]);
		expect(JSON.stringify(shape)).not.toContain('COUNT');
	});
	it('repeats a short query up to the minimum, and stops at the maximum', () => {
		expect(codeShape(sql, 9)).toHaveLength(9);
		expect(codeShape(Array(30).fill('SELECT 1').join('\n'), 9, 12)).toHaveLength(12);
		expect(codeShape('  \n')).toEqual([]);
	});
});

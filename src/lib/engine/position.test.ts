import { describe, expect, it } from 'vitest';
import { lineColumn } from './position';

describe('lineColumn', () => {
	it('finds the first character', () => {
		expect(lineColumn('SELEC 1', 1)).toEqual({ line: 1, column: 1 });
	});

	it('counts lines and resets the column after a newline', () => {
		const sql = 'SELECT a,\n       b\nFROM nope';
		expect(lineColumn(sql, sql.indexOf('nope') + 1)).toEqual({ line: 3, column: 6 });
		expect(lineColumn(sql, sql.indexOf('b') + 1)).toEqual({ line: 2, column: 8 });
	});

	it('accepts the position just past the end (error at end of input)', () => {
		expect(lineColumn('SELECT', 7)).toEqual({ line: 1, column: 7 });
		expect(lineColumn('SELECT', 8)).toBeNull();
	});

	it('counts characters, not UTF-16 units', () => {
		// '😀' is one character to Postgres but two UTF-16 units to JavaScript.
		const sql = "SELECT '😀' x y";
		expect(lineColumn(sql, 13)).toEqual({ line: 1, column: 13 });
		expect([...sql][12]).toBe(' ');
	});

	it('rejects nonsense', () => {
		expect(lineColumn('SELECT 1', 0)).toBeNull();
		expect(lineColumn('SELECT 1', 1.5)).toBeNull();
		expect(lineColumn('', 1)).toEqual({ line: 1, column: 1 });
	});
});

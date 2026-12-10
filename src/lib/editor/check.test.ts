import { describe, expect, it } from 'vitest';
import { Text } from '@codemirror/state';
import { errorRange } from './check';

const mark = (sql: string, position: number | null) => {
	const r = errorRange(Text.of(sql.split('\n')), position);
	return r && sql.slice(r.from, r.to);
};

describe('errorRange (where the check underlines)', () => {
	it('marks the word Postgres points at', () => {
		expect(mark('SELEC 1', 1)).toBe('SELEC');
		expect(mark('SELECT nope FROM orders', 8)).toBe('nope');
		expect(mark('SELECT * FROM t WHERE x = $1', 27)).toBe('$1');
	});
	it('marks a whole quoted name', () => {
		expect(mark('SELECT "Order Total" FROM t', 8)).toBe('"Order Total"');
		expect(mark('SELECT "a""b" FROM t', 8)).toBe('"a""b"');
	});
	it('marks one character for punctuation', () => {
		expect(mark('SELECT 1,, 2', 10)).toBe(',');
	});
	it('marks the last character typed at end of input, skipping trailing space', () => {
		expect(mark('SELECT * FROM orders WHERE (', 29)).toBe('(');
		expect(mark('SELECT * FROM orders WHERE (\n  ', 32)).toBe('(');
	});
	it('marks the character before a line break, and nothing on an empty line', () => {
		expect(mark('SELECT a,\nFROM t', 10)).toBe(',');
		expect(mark('SELECT 1\n\nx', 10)).toBeNull();
	});
	it('gives nothing without a usable position', () => {
		expect(mark('SELECT 1; SELECT 2', null)).toBeNull();
		expect(mark('SELECT 1', 0)).toBeNull();
		expect(mark('', 1)).toBeNull();
		expect(mark('   ', 4)).toBeNull();
	});
});

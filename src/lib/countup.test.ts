import { describe, expect, it } from 'vitest';
import { countAt } from './countup.js';

describe('countAt', () => {
	it('starts at 0 and ends exactly on the value', () => {
		expect(countAt(7, 0)).toBe(0);
		expect(countAt(7, 1)).toBe(7);
		expect(countAt(7, 2)).toBe(7);
		expect(countAt(7, -1)).toBe(0);
	});
	it('eases out: past half the value at half the time, and never goes back', () => {
		expect(countAt(100, 0.5)).toBeGreaterThan(50);
		let last = 0;
		for (let p = 0; p <= 1; p += 0.05) {
			expect(countAt(100, p)).toBeGreaterThanOrEqual(last);
			last = countAt(100, p);
		}
	});
});

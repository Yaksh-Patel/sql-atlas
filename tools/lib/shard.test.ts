import { describe, expect, it } from 'vitest';
import { assignShards, listProblems, weigh, type ListedTest } from './shard';

const t = (file: string, ...titles: string[]): ListedTest => ({
	id: [file, ...titles].join(' › '),
	project: 'chrome',
	file
});

describe('e2e sharding', () => {
	it('weighs unrecorded tests by their file, then by everything', () => {
		const tests = [t('a.spec.ts', 'x'), t('a.spec.ts', 'y'), t('a.spec.ts', 'new'), t('b.spec.ts', 'new')];
		const d = { 'a.spec.ts › x': 2, 'a.spec.ts › y': 10 };
		expect(weigh(tests, d)).toEqual([2, 10, 10, 10]);
		expect(weigh(tests, {})).toEqual([1, 1, 1, 1]);
	});

	it('puts every test on exactly one shard and evens out the time', () => {
		// Heavy and light tests alternating, as in submit.spec.ts: a split by position would put
		// all the heavy ones on every other shard.
		const weights = Array.from({ length: 200 }, (_, i) => (i % 2 ? 1 : 9));
		const shard = assignShards(weights, 8);
		expect(shard).toHaveLength(200);
		expect(shard.every((s) => s >= 0 && s < 8)).toBe(true);
		const load = new Array(8).fill(0);
		shard.forEach((s, i) => (load[s] += weights[i]));
		expect(Math.max(...load) - Math.min(...load)).toBeLessThanOrEqual(1);
		expect(assignShards(weights, 8)).toEqual(shard); // deterministic
	});

	it('flags names a test list would match more than once', () => {
		expect(listProblems([t('a.spec.ts', 'x'), t('a.spec.ts', 'y')])).toEqual([]);
		expect(listProblems([t('a.spec.ts', 'x'), t('a.spec.ts', 'x', 'y')])).toHaveLength(1);
	});
});

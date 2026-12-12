/**
 * Splitting the e2e tests over CI runners by time, not by count (chunk 21b). Playwright's own
 * `--shard` cuts the test list into runs of equal length in file order, so the slow
 * submit.spec.ts tests landed together on a few shards (83–362 s on one run). Here each test
 * weighs what it took on a recorded run (`e2e/durations.json`), and the heaviest test goes to the
 * lightest shard first (longest-processing-time first). Pure; tools/e2e-shard.ts is the CLI.
 */

export interface ListedTest {
	/** `file › describe › title`, file relative to the test folder: what a `--test-list` line holds. */
	id: string;
	project: string;
	file: string;
}

/** Seconds per test id, from a recorded run. */
export type Durations = Record<string, number>;

/**
 * A weight for every test: its recorded time, or for a test the record doesn't know (new since
 * it was made), the median of its file's recorded tests, else of all recorded tests.
 */
export function weigh(tests: ListedTest[], durations: Durations): number[] {
	const median = (xs: number[]) => {
		if (!xs.length) return undefined;
		const s = [...xs].sort((a, b) => a - b);
		return s[Math.floor(s.length / 2)];
	};
	const known = tests.filter((t) => durations[t.id] !== undefined);
	const all = median(known.map((t) => durations[t.id])) ?? 1;
	const byFile = new Map<string, number | undefined>();
	return tests.map((t) => {
		const d = durations[t.id];
		if (d !== undefined) return d;
		if (!byFile.has(t.file)) byFile.set(t.file, median(known.filter((k) => k.file === t.file).map((k) => durations[k.id])));
		return byFile.get(t.file) ?? all;
	});
}

/**
 * The shard (0-based) of each test: heaviest first, each to the shard with the least time so far
 * (ties: the lower shard, and equal weights in list order). Deterministic, so every runner works
 * out the same split.
 */
export function assignShards(weights: number[], total: number): number[] {
	const order = weights.map((_, i) => i).sort((a, b) => weights[b] - weights[a] || a - b);
	const load = new Array<number>(total).fill(0);
	const shard = new Array<number>(weights.length);
	for (const i of order) {
		let best = 0;
		for (let s = 1; s < total; s++) if (load[s] < load[best]) best = s;
		shard[i] = best;
		load[best] += weights[i];
	}
	return shard;
}

/**
 * `--test-list` matches a line against the start of a test's title path, so one test's path must
 * never be the start of another's (and a title can't hold `›`: tools/e2e-shard.ts checks that).
 * Returns the problems found.
 */
export function listProblems(tests: ListedTest[]): string[] {
	const problems: string[] = [];
	const ids = new Set<string>();
	for (const t of tests) {
		const key = `${t.project} ${t.id}`;
		if (ids.has(key)) problems.push(`duplicate test: ${t.id}`);
		ids.add(key);
	}
	for (const t of tests) {
		for (const u of tests) {
			if (t !== u && t.project === u.project && u.id.startsWith(`${t.id} › `)) {
				problems.push(`${t.id} would also pick ${u.id}`);
			}
		}
	}
	return problems;
}

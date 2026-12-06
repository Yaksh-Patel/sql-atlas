// Generated test: two counts of a large supply room (about 360 items, 1,300 lines), from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger supply room';
export const checks = 'About 360 items over two counts, with codes typed in every way, items split over shelves, repeated lines, blanks, and items added and removed: catches line-by-line joins and lost rows at scale.';

const PREFIXES = ['GLV', 'MSK', 'SWB', 'DRS', 'BND', 'TNG', 'BIB', 'ICE', 'RBD', 'TAP', 'SPC', 'PHY', 'DEN', 'GAU'] as const;
const SHELVES = ['A', 'B', 'C', 'D', 'E', 'F'] as const;

/** A hand-typed spelling of the code: sometimes lower case, sometimes with a stray space at either end. */
function typed(rand: () => number, code: string): string {
	let s = rand() < 0.2 ? code.toLowerCase() : code;
	if (rand() < 0.12) s = ' ' + s;
	if (rand() < 0.12) s = s + ' ';
	return s;
}

/** Splits a total into 1-3 lines; a line of 0 is sometimes left blank. */
function lines(rand: () => number, total: number): (number | null)[] {
	const k = randInt(rand, 1, 3);
	let parts: number[];
	if (k === 2 && total % 2 === 0 && rand() < 0.3) {
		parts = [total / 2, total / 2]; // two identical boxes
	} else {
		const cuts = Array.from({ length: k - 1 }, () => randInt(rand, 0, total)).sort((a, b) => a - b);
		parts = [...cuts, total].map((c, i, all) => c - (i ? all[i - 1] : 0));
	}
	return parts.map((q) => (q === 0 && rand() < 0.5 ? null : q));
}

export default function generate(): string {
	const rand = seededRandom(45122026);
	const codes = new Set<string>();
	while (codes.size < 360) codes.add(`${pick(rand, PREFIXES)}-${String(randInt(rand, 1, 60)).padStart(2, '0')}`);
	const prev: string[] = [];
	const latest: string[] = [];
	const add = (rows: string[], code: string, total: number) => {
		for (const q of lines(rand, total)) {
			const shelf = `${pick(rand, SHELVES)}${randInt(rand, 1, 6)}`;
			rows.push(`(${rows.length + 1}, '${shelf}', '${typed(rand, code)}', ${q ?? 'NULL'})`);
		}
	};
	for (const code of codes) {
		const r = rand();
		const onPrev = r >= 0.08; // 8% are new on the latest count
		const onLatest = r < 0.08 || r >= 0.16; // another 8% have gone
		const before = rand() < 0.05 ? 0 : randInt(rand, 1, 200);
		const after = rand() < 0.55 ? before : rand() < 0.05 ? 0 : randInt(rand, 1, 200);
		if (onPrev) add(prev, code, before);
		if (onLatest) add(latest, code, after);
	}
	return `INSERT INTO previous_count VALUES\n${prev.join(',\n')};\nINSERT INTO latest_count VALUES\n${latest.join(',\n')};\n`;
}

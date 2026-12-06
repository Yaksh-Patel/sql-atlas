// Generated test: about 2,000 verifications on 1,000 accounts, numbers typed in many shapes, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'About 2,000 verifications on 1,000 accounts, numbers typed in every shape with some blanks: catches separators left in, wrong prefixes, blanks kept and rows counted instead of accounts.';

// Fictional UK ranges set aside for films and TV, as [prefix of the 10 digits, digit groups].
const RANGES = [
	{ start: '7700900', groups: [4, 6] },
	{ start: '7700900', groups: [4, 3, 3] },
	{ start: '1134960', groups: [3, 3, 4] },
	{ start: '1614960', groups: [3, 3, 4] },
	{ start: '2079460', groups: [2, 4, 4] }
] as const;
const SEPARATORS = [' ', ' ', '-', '.', ''] as const;
const BLANKS = ['NULL', "''", "'   '"] as const;

export default function generate(): string {
	const rand = seededRandom(48122026);
	const start = Date.UTC(2023, 0, 1);
	const time = () => pgTimestamp(new Date(start + randInt(rand, 0, 3 * 365 * 86_400 - 1) * 1000));

	// A pool of 700 numbers, so some land on more than one account.
	const pool: { digits: string; groups: readonly number[] }[] = [];
	for (let k = 0; k < 700; k++) {
		const r = pick(rand, RANGES);
		pool.push({ digits: r.start + String(randInt(rand, 0, 999)).padStart(3, '0'), groups: r.groups });
	}

	const typed = (n: { digits: string; groups: readonly number[] }) => {
		const parts: string[] = [];
		let at = 0;
		for (const g of n.groups) {
			parts.push(n.digits.slice(at, at + g));
			at += g;
		}
		const sep = pick(rand, SEPARATORS);
		const joinParts = (ps: string[]) =>
			ps.reduce((acc, p, i) => (i === 0 ? p : acc + (rand() < 0.8 ? sep : pick(rand, SEPARATORS)) + p), '');
		const style = rand();
		if (style < 0.55) {
			const first = rand() < 0.2 ? `(0${parts[0]})` : `0${parts[0]}`;
			return joinParts([first, ...parts.slice(1)]);
		}
		const prefix = rand() < 0.6 ? '+44' : '0044';
		return prefix + pick(rand, [' ', '', '-', '.']) + joinParts(parts);
	};

	const rows: string[] = [];
	let id = 810001;
	for (let user = 4001; user <= 5000; user++) {
		const own = pick(rand, pool);
		for (let k = randInt(rand, 1, 3); k > 0; k--) {
			if (rand() < 0.05) {
				rows.push(`(${id++}, ${user}, ${pick(rand, BLANKS)}, '${time()}')`);
				continue;
			}
			const n = rand() < 0.85 ? own : pick(rand, pool);
			rows.push(`(${id++}, ${user}, '${typed(n)}', '${time()}')`);
		}
	}
	return `INSERT INTO phone_verifications VALUES\n${rows.join(',\n')};\n`;
}

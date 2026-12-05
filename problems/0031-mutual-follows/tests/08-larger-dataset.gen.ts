// Generated test: a follow graph of 150 users (about 1,500 rows), with repeated rows and self-follows, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'A follow graph of 150 users with some follows logged twice and a few self-follows: catches pairs listed twice, fan-out from repeated rows and joins on the wrong columns.';

export default function generate(): string {
	const rand = seededRandom(20251207);
	const start = Date.UTC(2023, 0, 1);
	const time = () => pgTimestamp(new Date(start + randInt(rand, 0, 3 * 365 * 86_400 - 1) * 1000));
	const seen = new Set<string>();
	const rows: string[] = [];
	const add = (a: number, b: number) => {
		rows.push(`(${a}, ${b}, '${time()}')`);
		if (rand() < 0.06) rows.push(`(${a}, ${b}, '${time()}')`); // logged twice
	};
	for (let k = 0; k < 900; k++) {
		const a = randInt(rand, 4001, 4150);
		const b = randInt(rand, 4001, 4150);
		if (a === b || seen.has(`${a}-${b}`)) continue;
		seen.add(`${a}-${b}`);
		add(a, b);
		if (rand() < 0.35 && !seen.has(`${b}-${a}`)) {
			seen.add(`${b}-${a}`);
			add(b, a);
		}
	}
	for (let k = 0; k < 8; k++) {
		const u = randInt(rand, 4001, 4150);
		rows.push(`(${u}, ${u}, '${time()}')`);
	}
	return `INSERT INTO follows VALUES\n${rows.join(',\n')};\n`;
}

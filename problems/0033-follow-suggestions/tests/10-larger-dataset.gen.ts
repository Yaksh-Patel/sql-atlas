// Generated test: a follow graph of 120 users (about 780 rows), with repeated rows and self-follows, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'A follow graph of 120 users, with some follows logged twice and a few self-follows: catches inflated counts, missed exclusions, ties at the cut and joins that multiply rows.';

export default function generate(): string {
	const rand = seededRandom(20261206);
	const start = Date.UTC(2023, 0, 1);
	const time = () => pgTimestamp(new Date(start + randInt(rand, 0, 3 * 365 * 86_400 - 1) * 1000));
	const seen = new Set<string>();
	const rows: string[] = [];
	const add = (a: number, b: number) => {
		if (a === b || seen.has(`${a}-${b}`)) return;
		seen.add(`${a}-${b}`);
		rows.push(`(${a}, ${b}, '${time()}')`);
		if (rand() < 0.07) rows.push(`(${a}, ${b}, '${time()}')`); // logged twice
	};
	// A few popular accounts draw many followers, so counts vary and ties are common.
	const popular = [4003, 4017, 4042, 4088, 4101];
	for (let user = 4001; user <= 4120; user++) {
		const following = randInt(rand, 1, 9);
		for (let k = 0; k < following; k++) {
			const target = rand() < 0.15 ? popular[randInt(rand, 0, popular.length - 1)] : randInt(rand, 4001, 4120);
			add(user, target);
			if (rand() < 0.3) add(target, user); // follow back
		}
	}
	for (let k = 0; k < 10; k++) {
		const u = randInt(rand, 4001, 4120);
		rows.push(`(${u}, ${u}, '${pgTimestamp(new Date(Date.UTC(2023, 0, 1) + randInt(rand, 0, 364 * 86_400) * 1000))}')`);
	}
	return `INSERT INTO follows VALUES\n${rows.join(',\n')};\n`;
}

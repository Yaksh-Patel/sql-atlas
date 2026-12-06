// Generated test: two months of evening viewing for 80 accounts (about 2,700 plays), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Two months of household viewing for 80 accounts, with back-to-back plays, shared start times and unknown durations: catches wrong grain, joins that multiply rows, and slow approaches.';

const PLANS = ['basic', 'standard', 'premium'] as const;
const DEVICES = ['tv', 'mobile', 'tablet', 'web'] as const;

export default function generate(): string {
	const rand = seededRandom(20241206);
	const start = Date.UTC(2024, 8, 1); // 1 September 2024
	const viewers: string[] = [];
	const plays: string[] = [];
	let id = 1;
	for (let viewer = 1; viewer <= 80; viewer++) {
		viewers.push(`(${viewer}, '${pick(rand, PLANS)}')`);
		const screens = randInt(rand, 1, 5); // how many people in the household watch
		for (let day = 0; day < 61; day++) {
			if (rand() > 0.3) continue;
			// An evening session: each screen may start a play, on a whole minute, between 19:00 and 21:00.
			const ends: number[] = [];
			for (let s = 0; s < screens; s++) {
				if (rand() > 0.6) continue;
				let at: number;
				if (ends.length > 0 && rand() < 0.25) {
					at = pick(rand, ends); // starts the very second another play ends
				} else if (rand() < 0.5) {
					at = start + day * 86_400_000 + (19 * 60 + randInt(rand, 0, 120)) * 60_000;
				} else {
					// On a 10-minute grid, so several screens often start at the same second.
					at = start + day * 86_400_000 + (19 * 60 + randInt(rand, 0, 12) * 10) * 60_000;
				}
				const r = rand();
				const seconds = r < 0.05 ? 'NULL' : r < 0.07 ? '0' : String(randInt(rand, 10, 150) * 60);
				if (seconds !== 'NULL') ends.push(at + Number(seconds) * 1000);
				plays.push(`(${id++}, ${viewer}, '${pick(rand, DEVICES)}', '${pgTimestamp(new Date(at))}', ${seconds})`);
			}
		}
	}
	return (
		`INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);\n` +
		`INSERT INTO viewers VALUES\n${viewers.join(',\n')};\n` +
		`INSERT INTO plays VALUES\n${plays.join(',\n')};\n`
	);
}

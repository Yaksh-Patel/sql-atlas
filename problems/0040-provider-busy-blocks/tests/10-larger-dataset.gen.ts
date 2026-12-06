// Generated test: about nine weeks of diaries for 10 clinicians (about 2,000 appointments), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Nine weeks of diaries for 10 clinicians with double bookings, long sessions, back-to-back slots and cancellations: catches wrong grain, missed overlaps and slow approaches.';

const LENGTHS = [15, 15, 30, 30, 30, 45, 45, 60, 60, 90, 120, 240] as const;

export default function generate(): string {
	const rand = seededRandom(20261206);
	const start = Date.UTC(2024, 8, 2, 7, 0); // a Monday, 07:00
	const rows: string[] = [];
	let id = 5000;
	for (let provider = 100; provider < 110; provider++) {
		for (let day = 0; day < 63; day++) {
			if (day % 7 >= 5 || rand() < 0.15) continue; // weekends and days off
			let slot = randInt(rand, 0, 8); // quarter hours from 07:00
			for (let k = randInt(rand, 3, 8); k > 0 && slot < 52; k--) {
				const length = Math.min(pick(rand, LENGTHS), (56 - slot) * 15); // ends by 21:00
				const t = new Date(start + day * 86_400_000 + slot * 900_000);
				const status = rand() < 0.12 ? 'cancelled' : rand() < 0.1 ? 'no_show' : 'completed';
				rows.push(`(${id++}, ${1000 + randInt(rand, 0, 400)}, ${provider}, '${status}', '${pgTimestamp(t)}', ${length})`);
				// Next slot: often overlapping or back-to-back, sometimes after a gap.
				const r = rand();
				slot += r < 0.3 ? randInt(rand, 0, length / 15 - 1) : r < 0.6 ? length / 15 : length / 15 + randInt(rand, 1, 6);
			}
		}
	}
	return `INSERT INTO appointments VALUES\n${rows.join(',\n')};\n`;
}

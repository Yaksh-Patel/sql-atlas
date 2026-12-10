// Generated test: seven weeks of diaries for 10 clinicians (about 1,300 appointments), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Seven weeks of diaries for 10 clinicians with part overlaps, slots inside long sessions, back-to-back slots, cancellations and appointment ids out of time order: catches missed or doubled pairs, wrong overlap lengths and slow self-joins.';

const LENGTHS = [15, 15, 30, 30, 30, 45, 45, 60, 60, 90, 120, 240] as const;

export default function generate(): string {
	const rand = seededRandom(20261210);
	const start = Date.UTC(2025, 1, 3, 7, 0); // a Monday, 07:00
	const slots: string[] = [];
	for (let provider = 100; provider < 110; provider++) {
		for (let day = 0; day < 49; day++) {
			if (day % 7 >= 5 || rand() < 0.15) continue; // weekends and days off
			let slot = randInt(rand, 0, 8); // quarter hours from 07:00
			for (let k = randInt(rand, 3, 7); k > 0 && slot < 52; k--) {
				const length = Math.min(pick(rand, LENGTHS), (56 - slot) * 15); // ends by 21:00
				const t = new Date(start + day * 86_400_000 + slot * 900_000);
				const status = rand() < 0.12 ? 'cancelled' : rand() < 0.1 ? 'no_show' : 'completed';
				slots.push(`${1000 + randInt(rand, 0, 400)}, ${provider}, '${status}', '${pgTimestamp(t)}', ${length}`);
				// Next slot: now and then overlapping, often back to back, otherwise after a gap.
				const r = rand();
				slot += r < 0.15 ? randInt(rand, 0, length / 15 - 1) : r < 0.55 ? length / 15 : length / 15 + randInt(rand, 1, 6);
			}
		}
	}
	// Shuffle before numbering, so a later booking often starts earlier in the day.
	for (let i = slots.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[slots[i], slots[j]] = [slots[j], slots[i]];
	}
	const rows = slots.map((s, i) => `(${5000 + i}, ${s})`);
	return `INSERT INTO appointments VALUES\n${rows.join(',\n')};\n`;
}

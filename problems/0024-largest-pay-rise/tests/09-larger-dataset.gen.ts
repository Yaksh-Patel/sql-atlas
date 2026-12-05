// Generated test: pay histories for 250 people (about 1,000 records), some back-filled, from a fixed seed.
import { randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Pay histories for 250 people with rises, cuts, unchanged records and back-filled ids: catches histories that run into each other, wrong order and wrong grain.';

const DAY = 86_400_000;
const LAST = Date.UTC(2025, 11, 31);

export default function generate(): string {
	const rand = seededRandom(20261224);
	const records: string[] = [];
	const backfilled: string[] = [];
	for (let emp = 1; emp <= 250; emp++) {
		let t = Date.UTC(2015, 0, 1) + randInt(rand, 0, 365 * 9) * DAY;
		let salary = randInt(rand, 52, 180) * 500;
		const count = randInt(rand, 1, 7);
		for (let k = 0; k < count && t <= LAST; k++) {
			if (k > 0) {
				const r = rand();
				if (r < 0.6) salary = Math.round((salary * (100 + randInt(rand, 1, 120) / 10)) / 100);
				else if (r < 0.75) salary = Math.round((salary * (115 + randInt(rand, 0, 15))) / 100 / 500) * 500;
				else if (r < 0.88) salary = Math.max(26000, Math.round((salary * (100 - randInt(rand, 2, 15))) / 100));
				// otherwise unchanged: re-recorded on a change of job title
			}
			const row = `${emp}, '${new Date(t).toISOString().slice(0, 10)}', ${salary}`;
			(k > 0 && rand() < 0.12 ? backfilled : records).push(row);
			t += randInt(rand, 120, 600) * DAY;
		}
	}
	const rows = [...records, ...backfilled].map((row, i) => `(${i + 1}, ${row})`);
	return `INSERT INTO salary_history VALUES\n${rows.join(',\n')};\n`;
}

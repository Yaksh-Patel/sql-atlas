// Generated test: a year of bookings for 20 providers (about 1,600 appointments), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'A year of bookings for 20 providers: rates of every size, cancellations and future bookings throughout.';

export default function generate(): string {
	const rand = seededRandom(20261206);
	const start = Date.UTC(2024, 0, 1, 8, 0);
	const rows: string[] = [];
	let id = 5000;
	for (let provider = 100; provider < 120; provider++) {
		const noShow = 0.02 + rand() * 0.25; // this provider's share of no-shows among finished visits
		for (let k = randInt(rand, 30, 130); k > 0; k--) {
			const day = randInt(rand, 0, 365);
			const slot = randInt(rand, 0, 35); // quarter hours from 08:00
			const t = new Date(start + day * 86_400_000 + slot * 900_000);
			const r = rand();
			const status =
				day > 330 ? (r < 0.15 ? 'cancelled' : 'scheduled') : r < 0.12 ? 'cancelled' : rand() < noShow ? 'no_show' : 'completed';
			rows.push(`(${id++}, ${randInt(rand, 1000, 1999)}, ${provider}, '${status}', '${pgTimestamp(t)}')`);
		}
	}
	return `INSERT INTO appointments VALUES\n${rows.join(',\n')};\n`;
}

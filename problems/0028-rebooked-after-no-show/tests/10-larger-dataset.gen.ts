// Generated test: a year of bookings for 80 patients across 6 providers (about 1,500 appointments), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'A year of bookings for 80 patients and 6 providers, with no-shows, cancellations and repeat visits: catches joins that multiply rows and wrong windows.';

export default function generate(): string {
	const rand = seededRandom(20261207);
	const start = Date.UTC(2024, 0, 1, 8, 0);
	const rows: string[] = [];
	let id = 5000;
	for (let patient = 1000; patient < 1080; patient++) {
		const regular = 100 + randInt(rand, 0, 5); // the provider this patient usually sees
		const missRate = 0.05 + rand() * 0.3;
		for (let k = randInt(rand, 8, 30); k > 0; k--) {
			const provider = rand() < 0.75 ? regular : 100 + randInt(rand, 0, 5);
			const day = randInt(rand, 0, 365);
			const slot = randInt(rand, 0, 39); // quarter hours from 08:00
			const t = new Date(start + day * 86_400_000 + slot * 900_000);
			const r = rand();
			const status = day > 340 ? 'scheduled' : r < 0.1 ? 'cancelled' : rand() < missRate ? 'no_show' : 'completed';
			rows.push(`(${id++}, ${patient}, ${provider}, '${status}', '${pgTimestamp(t)}')`);
		}
	}
	return `INSERT INTO appointments VALUES\n${rows.join(',\n')};\n`;
}

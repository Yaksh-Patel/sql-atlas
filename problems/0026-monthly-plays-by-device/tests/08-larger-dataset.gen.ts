// Generated test: eighteen months of plays from 200 viewers (a few thousand rows), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'A few thousand plays from March 2024 to August 2025 on all four devices: catches wrong grain and plays leaking in from outside the half-year.';

export default function generate(): string {
	const rand = seededRandom(20261207);
	const start = Date.UTC(2024, 2, 1); // 1 March 2024
	const end = Date.UTC(2025, 8, 1); // 1 September 2025
	const rows: string[] = [];
	let id = 1;
	for (let viewer = 1; viewer <= 200; viewer++) {
		// Each viewer has a favourite device and uses it most of the time.
		const r = rand();
		const favourite = r < 0.45 ? 'tv' : r < 0.75 ? 'mobile' : r < 0.85 ? 'tablet' : 'web';
		for (let n = randInt(rand, 5, 50); n > 0; n--) {
			const t = new Date(start + Math.floor(rand() * ((end - start) / 1000)) * 1000);
			const device = rand() < 0.7 ? favourite : (['tv', 'mobile', 'tablet', 'web'] as const)[randInt(rand, 0, 3)];
			rows.push(`(${id++}, ${viewer}, '${device}', '${pgTimestamp(t)}')`);
		}
	}
	return `INSERT INTO plays VALUES\n${rows.join(',\n')};\n`;
}

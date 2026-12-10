// Generated test: about 3,000 web app loads over eight releases, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 3,000 loads over eight releases, with skewed load times and a few percent of timeouts: catches averages, PERCENTILE_DISC, timeouts as 0 and miscounted loads at scale.';

const RELEASES = ['5.0.0', '5.0.1', '5.1.0', '5.1.1', '5.2.0', '5.3.0', '5.4.0', '5.4.1'] as const;

export default function generate(): string {
	const rand = seededRandom(90112026);
	const rows: string[] = [];
	let id = 1;
	RELEASES.forEach((release, r) => {
		const start = Date.UTC(2026, 3, 1) + r * 14 * 86_400_000;
		// One release shipped a regression: slower, and far more timeouts.
		const slow = release === '5.2.0' ? 1.8 : 1;
		const timeoutRate = release === '5.2.0' ? 0.12 : 0.03;
		const n = randInt(rand, 250, 500);
		for (let k = 0; k < n; k++) {
			const at = pgTimestamp(new Date(start + randInt(rand, 0, 14 * 86_400 - 1) * 1000));
			// Log-normal-ish: most loads 400 ms to 1.5 s, a long tail towards 15 s.
			const ms = Math.round(slow * 350 * Math.exp(rand() * 1.4 + rand() * rand() * 2));
			const value = rand() < timeoutRate || ms >= 20_000 ? 'NULL' : String(ms);
			rows.push(`(${id++}, ${randInt(rand, 1, 900)}, '${release}', '${at}', ${value})`);
		}
	});
	return `INSERT INTO page_loads VALUES\n${rows.join(',\n')};\n`;
}

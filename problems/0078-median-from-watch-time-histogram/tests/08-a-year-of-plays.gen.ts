// Generated test: a year of plays rolled up into six genre histograms (about 1,300 buckets, about 2.7 million plays), from a fixed seed.
import { seededRandom } from '../../../tools/lib/rng';

export const name = 'A year of plays';
export const checks =
	'Six genres with buckets from 0 to 240 minutes, about 2.7 million plays in total, skewed towards short plays with a bump near the typical runtime, and about a tenth of the buckets emptied to 0: catches unweighted percentiles and running totals across genres at scale, with odd and even totals. Expanding every play into its own row here would take far too long.';

const GENRES: [string, number][] = [
	['drama', 95],
	['comedy', 28],
	['thriller', 105],
	['documentary', 70],
	['animation', 22],
	['sci_fi', 120]
];

export default function generate(): string {
	const rand = seededRandom(78122026);
	const rows: string[] = [];
	for (const [genre, runtime] of GENRES) {
		for (let m = 0; m <= 240; m++) {
			if (rand() < 0.1) continue; // never seen a play of this length
			// many plays abandoned in the first minutes, a bump at the runtime, a long thin tail
			const early = 30000 * Math.exp(-m / 6);
			const bump = 9000 * Math.exp(-((m - runtime) ** 2) / (2 * 12 ** 2));
			const tail = 400;
			let plays = Math.round((early + bump + tail) * (0.7 + 0.6 * rand()));
			if (rand() < 0.1) plays = 0; // emptied by a clean-up
			rows.push(`('${genre}', ${m}, ${plays})`);
		}
	}
	for (let i = rows.length - 1; i > 0; i--) {
		const j = Math.floor(rand() * (i + 1));
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO watch_time_histogram VALUES\n${rows.join(',\n')};\n`;
}

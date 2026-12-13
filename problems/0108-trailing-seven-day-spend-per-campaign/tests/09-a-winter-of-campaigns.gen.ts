// Generated test: 18 campaigns over a winter of daily spend (about 900 rows), from a fixed seed.
import { randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A winter of campaigns';
export const checks =
	'18 campaigns from October 2024 to March 2025, spending on some days and pausing for days or weeks, across a year end and a month end, loaded in shuffled order: catches seven-row frames, frames one day too long or short, running totals, calendar weeks and campaigns mixed together at scale.';

const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(108_2026);
	const first = Date.UTC(2024, 9, 1);
	const rows: string[] = [];
	for (let id = 1; id <= 18; id++) {
		const start = randInt(rand, 0, 60);
		const days = randInt(rand, 60, 150);
		const busy = 0.35 + rand() * 0.5; // share of days with spend
		const base = randInt(rand, 30, 350);
		const cap = rand() < 0.3 ? base : null; // a capped campaign often spends exactly its cap
		let pausedUntil = -1;
		for (let d = start; d < Math.min(start + days, 182); d++) {
			if (d < pausedUntil) continue;
			if (rand() < 0.04) {
				pausedUntil = d + randInt(rand, 3, 20); // a pause
				continue;
			}
			if (rand() > busy) continue;
			const cents = cap !== null && rand() < 0.6 ? cap * 100 : Math.round(base * 100 * (0.5 + rand()));
			const date = new Date(first + d * DAY).toISOString().slice(0, 10);
			rows.push(`(${id}, '${date}', ${(cents / 100).toFixed(2)})`);
		}
	}
	// Loaded in no particular order, as backfilled invoices would be.
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO daily_spend VALUES\n${rows.join(',\n')};\n`;
}

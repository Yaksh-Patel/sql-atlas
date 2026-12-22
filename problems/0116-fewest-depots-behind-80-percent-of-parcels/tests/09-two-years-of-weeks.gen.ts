// Generated test: eight depots over 104 weeks (about 4,000 rows), from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two years of weeks';
export const checks =
	'Eight depots over 104 weeks from January 2024, with closed days, closed weeks and equal volumes, loaded in shuffled order: catches a wrong order, a wrong stopping point and mixed-up weeks at scale.';

const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(116_2026);
	const first = Date.UTC(2024, 0, 1); // a Monday
	const rows: string[] = [];
	for (let week = 0; week < 104; week++) {
		const level = pick(rand, [1, 2, 4] as const); // some weeks are more uneven than others
		for (let depot = 1; depot <= 8; depot++) {
			if (rand() < 0.08) continue; // closed all week
			const base = Math.max(50, Math.round(1500 * rand() ** level));
			const steady = rand() < 0.3; // the same round volume every day, so weekly totals can tie
			for (let d = 0; d < 7; d++) {
				if (rand() < (d === 6 ? 0.6 : 0.2)) continue; // closed that day
				const parcels = steady ? 200 : Math.max(1, Math.round(base * (0.6 + rand() * 0.8)));
				const date = new Date(first + (week * 7 + d) * DAY).toISOString().slice(0, 10);
				rows.push(`(${depot}, '${date}', ${parcels})`);
			}
		}
	}
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO depot_daily_volumes VALUES\n${rows.join(',\n')};\n`;
}

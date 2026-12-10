// Generated test: 60 campaigns over a season of daily figures, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A season of campaigns';
export const checks =
	'60 campaigns with up to 120 days each (about 4,000 rows), busy and quiet days, paused days, a few campaigns never served and two that never got an impression: catches daily-rate averages, whole-number division and lost campaigns at scale.';

const NAMES = ['Spring bulbs', 'Herb kit launch', 'Houseplant care', 'Autumn trees', 'Seed swap', 'Rose season', 'Compost guide', 'Pond plants', 'Gift cards', 'Cactus corner'] as const;
const CHANNELS = ['search', 'social', 'email', 'display', 'video'] as const;
const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(94_2025);
	const campaigns: string[] = [];
	const stats: string[] = [];
	for (let id = 1; id <= 60; id++) {
		campaigns.push(`(${id}, '${pick(rand, NAMES)}', '${pick(rand, CHANNELS)}')`);
		if (id % 17 === 0) continue; // never served: no rows
		const start = Date.UTC(2025, 2, 1) + randInt(rand, 0, 120) * DAY;
		const days = randInt(rand, 1, 120);
		const neverShown = id % 29 === 0; // switched on, never shown
		const rate = 0.002 + rand() * 0.05;
		for (let d = 0; d < days; d++) {
			const date = new Date(start + d * DAY).toISOString().slice(0, 10);
			if (neverShown || rand() < 0.06) {
				stats.push(`(${id}, '${date}', 0, 0)`);
				continue;
			}
			// Mostly ordinary days, now and then a launch-sized one.
			const impressions = rand() < 0.08 ? randInt(rand, 20_000, 120_000) : randInt(rand, 50, 6_000);
			const dayRate = rate * (0.3 + rand() * 1.4) * (impressions < 1_000 ? 2 : 1);
			const clicks = Math.min(impressions, Math.round(impressions * dayRate));
			stats.push(`(${id}, '${date}', ${impressions}, ${clicks})`);
		}
	}
	return [
		`INSERT INTO campaigns VALUES\n${campaigns.join(',\n')};`,
		``,
		`INSERT INTO daily_ad_stats VALUES\n${stats.join(',\n')};`,
		``
	].join('\n');
}

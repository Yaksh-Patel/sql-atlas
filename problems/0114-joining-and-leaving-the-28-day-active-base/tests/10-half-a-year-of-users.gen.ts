// Generated test: 150 users over six and a half months (about 2,200 events), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Half a year of users';
export const checks =
	'150 users from December to mid-June with breaks of every length, many of them 27 to 30 days, several events on some days and ids out of time order: catches wrong grain and off-by-one windows at scale.';

const USERS = 150;
const DAY = 86_400_000;
const START = Date.UTC(2024, 11, 1); // 1 December 2024
const END = Date.UTC(2025, 5, 15); // up to 14 June 2025
const TYPES = ['app_open', 'note_create', 'note_edit', 'note_share', 'search'] as const;
const PLATFORMS = ['web', 'ios', 'android'] as const;

export default function generate(): string {
	const rand = seededRandom(114122026);
	const events: { user: number; at: number }[] = [];
	for (let u = 1; u <= USERS; u++) {
		let day = START + randInt(rand, 0, 170) * DAY;
		while (day < END) {
			for (let k = rand() < 0.3 ? randInt(rand, 2, 3) : 1; k > 0; k--) {
				events.push({ user: u, at: day + randInt(rand, 0, 86_399) * 1000 });
			}
			// Some users stop for good.
			if (rand() < 0.03) break;
			const roll = rand();
			const gap = roll < 0.7 ? randInt(rand, 1, 9) : roll < 0.85 ? randInt(rand, 10, 26) : roll < 0.95 ? randInt(rand, 27, 30) : randInt(rand, 31, 70);
			day += gap * DAY;
		}
	}
	// Event ids are handed out in a shuffled order, so they are not in time order.
	const ids = events.map((_, i) => i + 1);
	for (let i = ids.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[ids[i], ids[j]] = [ids[j], ids[i]];
	}
	const rows = events.map(
		(e, i) => `(${ids[i]}, ${e.user}, '${pick(rand, TYPES)}', '${pick(rand, PLATFORMS)}', '${pgTimestamp(new Date(e.at))}')`
	);
	return `INSERT INTO events VALUES\n${rows.join(',\n')};\n`;
}

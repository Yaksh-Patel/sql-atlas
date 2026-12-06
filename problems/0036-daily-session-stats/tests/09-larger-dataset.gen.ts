// Generated test: three weeks of sessions for 30 users (about 2,500 events), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Three weeks of activity for 30 users, with overlapping users, exact 30-minute gaps and late-night sessions: catches wrong grain, gaps measured across users, and slow approaches.';

const TYPES = ['app_open', 'note_create', 'note_edit', 'note_share', 'search'] as const;
const PLATFORMS = ['web', 'ios', 'android'] as const;

export default function generate(): string {
	const rand = seededRandom(20241206);
	const start = Date.UTC(2024, 3, 1) / 1000; // 1 April 2024, in seconds
	const events: { user: number; t: number }[] = [];
	for (let user = 1; user <= 30; user++) {
		let last = -Infinity; // the user's latest event so far
		for (let day = 0; day < 21; day++) {
			if (rand() >= 0.45) continue;
			const sessions = randInt(rand, 1, 3);
			for (let s = 0; s < sessions; s++) {
				// Sessions start anywhere in the day, but always more than 30 minutes after the last one.
				let t = start + day * 86_400 + randInt(rand, 6 * 3_600, 23 * 3_600 + 59 * 60);
				if (t <= last + 1_800) t = last + 1_801 + randInt(rand, 0, 5_400);
				for (let k = randInt(rand, 1, 8); k > 0; k--) {
					events.push({ user, t });
					last = t;
					const r = rand();
					t += r < 0.1 ? 1_800 : r < 0.15 ? 0 : randInt(rand, 20, 1_800);
				}
			}
		}
	}
	// Event ids in no particular order relative to time.
	const ids = events.map((_, i) => i + 1);
	for (let i = ids.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[ids[i], ids[j]] = [ids[j], ids[i]];
	}
	const rows = events.map(
		(e, i) =>
			`(${ids[i]}, ${e.user}, '${pick(rand, TYPES)}', '${pick(rand, PLATFORMS)}', '${pgTimestamp(new Date(e.t * 1000))}')`,
	);
	return `INSERT INTO events VALUES\n${rows.join(',\n')};\n`;
}

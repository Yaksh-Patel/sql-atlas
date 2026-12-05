// Generated test: 400 signups from mid-February to mid-April 2024 with their first weeks of events, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = '400 signups around March with a few thousand events: catches counting events, ignoring step order, and the cohort boundaries at scale.';

const OTHER = ['app_open', 'note_edit', 'search', 'upgrade_view'] as const;

export default function generate(): string {
	const rand = seededRandom(20241219);
	const start = Date.UTC(2024, 1, 15); // 15 February 2024
	const users: string[] = [];
	const events: string[] = [];
	let id = 1;
	const event = (user: number, type: string, at: number) => {
		events.push(`(${id++}, ${user}, '${type}', '${pgTimestamp(new Date(at))}')`);
	};
	for (let user = 1; user <= 400; user++) {
		const signup = start + randInt(rand, 0, 60 * 86_400 - 1) * 1000;
		users.push(`(${user}, '${pgTimestamp(new Date(signup))}')`);
		const later = (maxDays: number) => signup + randInt(rand, 60, maxDays * 86_400) * 1000;
		// Background activity.
		for (let k = randInt(rand, 0, 6); k > 0; k--) event(user, pick(rand, OTHER), later(21));
		// Some users share a team note early, before writing anything.
		if (rand() < 0.2) event(user, 'note_share', signup + randInt(rand, 30, 3_600) * 1000);
		if (rand() < 0.65) {
			const first = later(10);
			event(user, 'note_create', first);
			for (let k = randInt(rand, 0, 4); k > 0; k--) event(user, 'note_create', first + randInt(rand, 60, 14 * 86_400) * 1000);
			if (rand() < 0.45) {
				for (let k = randInt(rand, 1, 3); k > 0; k--) event(user, 'note_share', first + randInt(rand, 60, 14 * 86_400) * 1000);
			}
		}
	}
	return `INSERT INTO users VALUES\n${users.join(',\n')};\nINSERT INTO events VALUES\n${events.join(',\n')};\n`;
}

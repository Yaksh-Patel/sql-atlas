// Generated test: 600 signups over 16 weeks around the turn of the year, with their first month of events, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = '600 signups from October 2024 to January 2025 with a few thousand events: catches counting events, the wrong week-1 window and the year boundary at scale.';

const TYPES = ['app_open', 'note_create', 'note_edit', 'note_share', 'search'] as const;

export default function generate(): string {
	const rand = seededRandom(20241220);
	const start = Date.UTC(2024, 9, 7); // Monday 7 October 2024
	const users: string[] = [];
	const events: string[] = [];
	let id = 1;
	for (let user = 1; user <= 600; user++) {
		const signup = start + randInt(rand, 0, 16 * 7 * 86_400 - 1) * 1000;
		users.push(`(${user}, '${pgTimestamp(new Date(signup))}')`);
		const keen = rand(); // how likely the user is to come back on a given day
		for (let day = 0; day < 28; day++) {
			if (rand() >= keen * (day === 0 ? 0.9 : 0.35)) continue;
			for (let k = randInt(rand, 1, 3); k > 0; k--) {
				const t = signup + (day * 86_400 + randInt(rand, 0, 86_399)) * 1000;
				events.push(`(${id++}, ${user}, '${pick(rand, TYPES)}', '${pgTimestamp(new Date(t))}')`);
			}
		}
	}
	return `INSERT INTO users VALUES\n${users.join(',\n')};\nINSERT INTO events VALUES\n${events.join(',\n')};\n`;
}

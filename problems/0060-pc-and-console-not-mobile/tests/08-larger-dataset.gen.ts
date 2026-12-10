// Generated test: 400 players and about 6,000 sessions across three seasons, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 6,000 sessions from April to December 2025 by 400 players with different platform habits, plus guest sessions: catches UNION, precedence, NOT IN with guests, duplicates and a wrong season window at scale.';

const PLATFORMS = ['pc', 'console', 'mobile'];

export default function generate(): string {
	const rand = seededRandom(60092026);
	const start = Date.UTC(2025, 3, 1); // 1 April 2025
	const days = 274; // to the end of December
	const players: string[] = [];
	const sessions: string[] = [];
	let id = 50001;
	const add = (player: string, platform: string) => {
		const t = start + randInt(rand, 0, days * 1440 - 1) * 60_000;
		const end = t + randInt(rand, 5, 180) * 60_000;
		sessions.push(`(${id++}, ${player}, '${platform}', '${pgTimestamp(new Date(t))}', '${pgTimestamp(new Date(end))}')`);
	};
	for (let p = 3001; p <= 3400; p++) {
		players.push(`(${p}, 'player${p}')`);
		// Each player plays each platform with their own likelihood, some never.
		const habits = PLATFORMS.map(() => (rand() < 0.4 ? 0 : rand()));
		const n = randInt(rand, 0, 30);
		for (let k = 0; k < n; k++) {
			const total = habits[0] + habits[1] + habits[2];
			if (total === 0) break;
			let r = rand() * total;
			let i = 0;
			while (r >= habits[i]) {
				r -= habits[i];
				i++;
			}
			add(String(p), PLATFORMS[i]);
		}
	}
	for (let k = 0; k < 300; k++) add('NULL', PLATFORMS[randInt(rand, 0, 2)]);
	return `INSERT INTO players VALUES\n${players.join(',\n')};\n\nINSERT INTO sessions VALUES\n${sessions.join(',\n')};\n`;
}

// Generated test: two and a half years of posts from 600 members, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A larger community';
export const checks = 'About 600 members and 5,000 posts from 2023 to December 2025, with October and November posts in every year, posts on the month edges, members who came back in December and deactivated accounts: catches date-range, year, status and join mistakes at scale, with ties on the October count.';

const WORDS = ['moss', 'fern', 'quilt', 'kiln', 'loom', 'seed', 'herb', 'clay', 'jam', 'bark', 'reed', 'wren'];
const SECOND = 1000;
const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(96122026);
	const users: string[] = [];
	const posts: string[] = [];
	let postId = 610001;
	const post = (user: number, at: number) => posts.push(`(${postId++}, ${user}, '${pgTimestamp(new Date(at))}')`);
	// A random moment in a month (month is 0-based), sometimes right on its first or last second.
	const inMonth = (year: number, month: number) => {
		const startMs = Date.UTC(year, month, 1);
		const endMs = Date.UTC(year, month + 1, 1);
		const r = rand();
		if (r < 0.04) return startMs;
		if (r < 0.08) return endMs - SECOND;
		if (r < 0.14) return endMs - DAY + randInt(rand, 1, 86_399) * SECOND; // the last day, after midnight
		return startMs + Math.floor(rand() * ((endMs - startMs) / SECOND)) * SECOND;
	};
	for (let u = 4001; u <= 4600; u++) {
		const handle = `${WORDS[u % WORDS.length]}_${WORDS[(u * 5) % WORDS.length]}${u - 4000}`;
		users.push(`(${u}, '${handle}', '${rand() < 0.1 ? 'deactivated' : 'active'}')`);
		// Background posting over 2023 to 2025 (any month, so some Octobers and Novembers of older years).
		const background = randInt(rand, 0, 6);
		for (let i = 0; i < background; i++) post(u, inMonth(randInt(rand, 2023, 2025), randInt(rand, 0, 11)));
		// October 2025, November 2025 and December 2025 activity.
		if (rand() < 0.65) {
			const oct = randInt(rand, 1, 5);
			for (let i = 0; i < oct; i++) post(u, inMonth(2025, 9));
		}
		if (rand() < 0.45) {
			const nov = randInt(rand, 1, 3);
			for (let i = 0; i < nov; i++) post(u, inMonth(2025, 10));
		}
		if (rand() < 0.35) post(u, inMonth(2025, 11));
	}
	return `INSERT INTO users VALUES\n${users.join(',\n')};\n` + `INSERT INTO posts VALUES\n${posts.join(',\n')};\n`;
}

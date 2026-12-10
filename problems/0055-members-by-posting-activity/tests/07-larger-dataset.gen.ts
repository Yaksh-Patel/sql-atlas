// Generated test: 400 accounts and about 1,800 posts from September to November 2025, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'About 400 accounts and 1,800 posts around October, with deactivated and late-joining accounts, deleted posts and posts on the edges of the month: catches wrong joins, counts and filters at scale.';

const KINDS = ['text', 'text', 'photo', 'photo', 'link', 'poll'];
const COUNTRIES = ['GB', 'GB', 'GB', 'IE', 'US', 'CA', 'AU', 'NZ', 'DE', 'NL'];

export default function generate(): string {
	const rand = seededRandom(55122026);
	const users: string[] = [];
	const posts: string[] = [];
	let postId = 600001;
	const sept = Date.UTC(2025, 8, 1);
	const edges = ['2025-10-01 00:00:00', '2025-09-30 23:59:59', '2025-10-31 23:59:59', '2025-11-01 00:00:00'];
	for (let id = 4001; id <= 4400; id++) {
		const status = rand() < 0.1 ? 'deactivated' : 'active';
		// Most joined well before October; some during it, a few after it.
		const r = rand();
		const joinedMs = r < 0.8 ? Date.UTC(2023, 0, 1) + randInt(rand, 0, 1000) * 86_400_000
			: r < 0.92 ? Date.UTC(2025, 9, 1) + randInt(rand, 0, 31 * 86_400 - 1) * 1000
				: Date.UTC(2025, 10, 1) + randInt(rand, 0, 20 * 86_400) * 1000;
		const country = COUNTRIES[randInt(rand, 0, COUNTRIES.length - 1)];
		const joined = pgTimestamp(new Date(joinedMs));
		users.push(`(${id}, 'member_${id}', '${country}', '${joined}', '${status}')`);
		const quiet = rand() < 0.25;
		const n = quiet ? randInt(rand, 0, 1) : randInt(rand, 0, 9);
		for (let k = 0; k < n; k++) {
			const at = rand() < 0.04 ? edges[randInt(rand, 0, 3)] : pgTimestamp(new Date(sept + randInt(rand, 0, 91 * 86_400 - 1) * 1000));
			if (at < joined) continue; // nobody posts before they join
			const deleted = rand() < 0.08 ? `'2025-12-01 09:00:00'` : 'NULL';
			posts.push(`(${postId++}, ${id}, '${KINDS[randInt(rand, 0, KINDS.length - 1)]}', '${at}', ${deleted})`);
		}
	}
	return `INSERT INTO users VALUES\n${users.join(',\n')};\n\nINSERT INTO posts VALUES\n${posts.join(',\n')};\n`;
}

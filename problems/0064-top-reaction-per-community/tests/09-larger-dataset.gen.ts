// Generated test: twelve communities and about 2,000 posts with reaction tallies, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'About 2,000 posts in twelve communities, with tallies as numbers, strings, 0 and null, many posts with {}, and two communities with nothing to show: catches wrong sums, dropped tallies and ranking mistakes at scale.';

const NAMES = ['Allotment Growers', 'Sourdough Circle', 'Knit & Natter', 'Balcony Herbs', 'Jam & Chutney', 'Pressed Flowers', 'Woodturning Corner', 'Bonsai Beginners', 'Seed Swappers', 'Quilting Bee', 'Pickling Pantry', 'Cacti Collectors'];
const REACTIONS = ['like', 'love', 'laugh', 'wow', 'sad', 'helpful'];
const KINDS = ['text', 'photo', 'photo', 'link', 'poll'];

export default function generate(): string {
	const rand = seededRandom(64122026);
	const start = Date.UTC(2025, 0, 1);
	const communities: string[] = [];
	const posts: string[] = [];
	let id = 600001;
	for (let c = 0; c < NAMES.length; c++) {
		const cid = 201 + c;
		communities.push(`(${cid}, '${NAMES[c]}', '${pgTimestamp(new Date(Date.UTC(2023, 1, 1) + c * 47 * 86_400_000))}')`);
		// Community 211 has no posts; 212 only has posts nobody reacted to, or whose tallies are 0 or null.
		if (c === 10) continue;
		const quiet = c === 11;
		// Each community favours a different reaction, so the top differs between communities.
		const favourite = REACTIONS[c % REACTIONS.length];
		const n = randInt(rand, 120, 240);
		for (let k = 0; k < n; k++) {
			const at = pgTimestamp(new Date(start + randInt(rand, 0, 300 * 86_400) * 1000));
			const parts: string[] = [];
			if (rand() >= 0.2) {
				for (const r of REACTIONS) {
					if (rand() >= (r === favourite ? 0.6 : 0.3)) continue;
					const v = quiet ? 0 : randInt(rand, 0, r === favourite ? 14 : 12);
					const style = rand();
					if (style < 0.05) parts.push(`"${r}": null`);
					else if (style < 0.2) parts.push(`"${r}": "${v}"`);
					else parts.push(`"${r}": ${v}`);
				}
			}
			posts.push(`(${id++}, ${cid}, ${randInt(rand, 4001, 4900)}, '${KINDS[randInt(rand, 0, KINDS.length - 1)]}', '${at}', '{${parts.join(', ')}}')`);
		}
	}
	return `INSERT INTO communities VALUES\n${communities.join(',\n')};\n\nINSERT INTO posts VALUES\n${posts.join(',\n')};\n`;
}

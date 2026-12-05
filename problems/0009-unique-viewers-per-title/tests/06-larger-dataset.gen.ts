// Generated test: 120 titles, 400 viewers and a few thousand plays, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'A few thousand plays over 120 titles, with rewatches and 20 titles nobody has played: catches wrong grain and dropped titles.';

const WORDS = ['Salt', 'Harbour', 'Glass', 'Kite', 'River', 'Lantern', 'Copper', 'Winter', 'Orchard', 'Signal', 'Moth', 'Tide'] as const;

export default function generate(): string {
	const rand = seededRandom(20261206);
	const titles: string[] = [];
	for (let id = 500; id < 620; id++) {
		const a = WORDS[id % WORDS.length];
		const b = WORDS[Math.floor(id / WORDS.length) % WORDS.length];
		titles.push(`(${id}, 'The ${a} ${b} ${id - 499}')`);
	}
	const plays: string[] = [];
	const start = Date.UTC(2024, 0, 1);
	let playId = 1;
	for (let viewer = 1; viewer <= 400; viewer++) {
		// Each viewer watches a handful of titles; titles 600-619 are never played.
		for (let n = randInt(rand, 1, 6); n > 0; n--) {
			const title = randInt(rand, 500, 599);
			for (let k = rand() < 0.3 ? randInt(rand, 2, 4) : 1; k > 0; k--) {
				const t = new Date(start + randInt(rand, 0, 364 * 86_400) * 1000);
				plays.push(`(${playId++}, ${viewer}, ${title}, '${pgTimestamp(t)}')`);
			}
		}
	}
	return `INSERT INTO titles VALUES\n${titles.join(',\n')};\n\nINSERT INTO plays VALUES\n${plays.join(',\n')};\n`;
}

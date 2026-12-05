// Generated test: 90 titles in six genres and a few thousand plays, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'A few thousand plays over 90 titles in six genres, with rewatches and about one play in twenty of unknown length: catches wrong grain and NULL handling at scale.';

const GENRES = ['drama', 'comedy', 'thriller', 'documentary', 'animation', 'sci_fi'] as const;
const WORDS = ['Salt', 'Harbour', 'Glass', 'Kite', 'River', 'Lantern', 'Copper', 'Winter', 'Orchard', 'Signal', 'Moth', 'Tide'] as const;

export default function generate(): string {
	const rand = seededRandom(20261225);
	const titles: string[] = [];
	const runtime = new Map<number, number>();
	for (let id = 500; id < 590; id++) {
		const genre = GENRES[id % GENRES.length];
		runtime.set(id, randInt(rand, 22, 150) * 60);
		titles.push(`(${id}, 'The ${pick(rand, WORDS)} ${pick(rand, WORDS)} ${id - 499}', '${genre}')`);
	}
	const plays: string[] = [];
	let playId = 1;
	for (let viewer = 1; viewer <= 300; viewer++) {
		for (let n = randInt(rand, 1, 8); n > 0; n--) {
			const title = randInt(rand, 500, 589);
			for (let k = rand() < 0.25 ? randInt(rand, 2, 4) : 1; k > 0; k--) {
				// Most plays stop early; some run to the end or past it (credits, autoplay).
				const full = runtime.get(title)!;
				const r = rand();
				const secs = r < 0.05 ? 'NULL' : r < 0.6 ? String(randInt(rand, 0, Math.floor(full / 3))) : String(randInt(rand, Math.floor(full / 3), full + 600));
				plays.push(`(${playId++}, ${viewer}, ${title}, ${secs})`);
			}
		}
	}
	return `INSERT INTO titles VALUES\n${titles.join(',\n')};\n\nINSERT INTO plays VALUES\n${plays.join(',\n')};\n`;
}

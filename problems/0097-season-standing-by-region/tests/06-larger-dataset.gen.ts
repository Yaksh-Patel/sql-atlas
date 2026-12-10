// Generated test: about 650 players in four regions, rated in 2502 and 2503 (ratings in steps of 10, so ties are common), from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 650 players in four regions, around 500 of them rated in 2503 with many ties and the rest only in 2502: catches the wrong grain and slow approaches at scale.';

const REGIONS = ['eu', 'na', 'latam', 'apac'] as const;
const SYLLABLES = ['ash', 'moss', 'fern', 'ember', 'tide', 'gale', 'rook', 'wren', 'flint', 'pip', 'dusk', 'brine', 'lark', 'thorn'];

export default function generate(): string {
	const rand = seededRandom(97_2503);
	const players: string[] = [];
	const ratings: string[] = [];
	for (let i = 0; i < 650; i++) {
		const id = 3001 + i;
		const handle = `${pick(rand, SYLLABLES)}${pick(rand, SYLLABLES)}${id}`;
		players.push(`(${id}, '${handle}', '${pick(rand, REGIONS)}')`);
		if (rand() < 0.75) ratings.push(`(2503, ${id}, ${randInt(rand, 0, 300) * 10})`);
		if (rand() < 0.6) ratings.push(`(2502, ${id}, ${randInt(rand, 0, 300) * 10})`);
	}
	for (let i = ratings.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[ratings[i], ratings[j]] = [ratings[j], ratings[i]];
	}
	return [`INSERT INTO players VALUES\n${players.join(',\n')};`, ``, `INSERT INTO season_ratings VALUES\n${ratings.join(',\n')};`, ``].join('\n');
}

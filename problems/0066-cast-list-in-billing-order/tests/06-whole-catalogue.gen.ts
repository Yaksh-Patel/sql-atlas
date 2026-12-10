// Generated test: about 150 titles and 900 credits, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Whole catalogue';
export const checks =
	'About 150 titles across six genres and 2018 to 2025, most with 2 to 12 credits loaded in shuffled order with gaps in the positions, and some with none: catches a missing ORDER BY in the aggregate, an inner join and the wrong year range at scale.';

const GENRES = ['drama', 'comedy', 'thriller', 'documentary', 'animation', 'sci_fi'] as const;
const FIRST = ['Ada', 'Bram', 'Cora', 'Dev', 'Elin', 'Fintan', 'Greta', 'Hal', 'Ines', 'Jory', 'Kasia', 'Leif', 'Maren', 'Nils', 'Orla', 'Piet', 'Quinn', 'Rosa', 'Soren', 'Tilde', 'Ugo', 'Vida', 'Wim', 'Yara'];
const LAST = ['Achterberg', 'Bellamy', 'Castellan', 'Drummond', 'Eskildsen', 'Farrow', 'Galloway', 'Hollins', 'Ivers', 'Jansen', 'Kowal', 'Lennox', 'Marlow', 'Nakamura', 'Ostrander', 'Pryce', 'Quayle', 'Rasmussen', 'Sallow', 'Thorne'];
const WORDS = ['Harbour', 'Ash', 'Meridian', 'Silent', 'Orchard', 'River', 'Stone', 'Glass', 'Winter', 'Ember', 'Northern', 'Lantern', 'Hollow', 'Crown', 'Paper', 'Iron'];

export default function generate(): string {
	const rand = seededRandom(66122026);
	const titles: string[] = [];
	const credits: string[] = [];
	for (let id = 600; id < 750; id++) {
		const genre = rand() < 0.45 ? 'drama' : pick(rand, GENRES);
		const year = randInt(rand, 2018, 2025);
		titles.push(`(${id}, '${pick(rand, WORDS)} ${pick(rand, WORDS)}', '${genre}', ${year})`);
		if (rand() < 0.12) continue; // no credits yet
		const size = randInt(rand, 1, 12);
		const names = new Set<string>();
		while (names.size < size) names.add(`${pick(rand, FIRST)} ${pick(rand, LAST)}`);
		let pos = 0;
		const rows: string[] = [];
		for (const n of names) {
			pos += rand() < 0.2 ? randInt(rand, 2, 4) : 1;
			rows.push(`(${id}, '${n}', ${pos})`);
		}
		for (let i = rows.length - 1; i > 0; i--) {
			const j = Math.floor(rand() * (i + 1));
			[rows[i], rows[j]] = [rows[j], rows[i]];
		}
		credits.push(...rows);
	}
	for (let i = titles.length - 1; i > 0; i--) {
		const j = Math.floor(rand() * (i + 1));
		[titles[i], titles[j]] = [titles[j], titles[i]];
	}
	return `INSERT INTO titles VALUES\n${titles.join(',\n')};\n` + `INSERT INTO cast_credits VALUES\n${credits.join(',\n')};\n`;
}

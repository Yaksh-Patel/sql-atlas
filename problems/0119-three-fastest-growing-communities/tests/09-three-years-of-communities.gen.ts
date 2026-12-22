// Generated test: 90 communities over 36 months (about 2,300 rows), from a fixed seed.
import { randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three years of communities';
export const checks =
	'90 communities from 2023 to 2025 with quiet months, late starts, silent years and many tiny ones, loaded in shuffled order; four communities tie on growth behind the leader, three of them on posts in 2025 as well, with two places left between them: catches a missing minimum, the wrong years and loosely broken ties at scale.';

const HOBBIES = ['Sourdough', 'Crochet', 'Allotment', 'Bonsai', 'Quilting', 'Foraging', 'Pickling', 'Lino Print', 'Dahlia', 'Basketry'] as const;
const GROUPS = ['Circle', 'Corner', 'Club', 'Bench', 'Friends', 'Beginners', 'Swap', 'Diary', 'Workshop'] as const;

export default function generate(): string {
	const rand = seededRandom(119_2025);
	const communities: string[] = [];
	const rows: string[] = [];
	const add = (id: number, year: number, month: number, posts: number) =>
		rows.push(`(${id}, '${year}-${String(month).padStart(2, '0')}-01', ${posts})`);
	for (let i = 0; i < 90; i++) {
		const id = 300 + i;
		communities.push(`(${id}, '${HOBBIES[i % 10]} ${GROUPS[Math.floor(i / 10)]}')`);
		if (i % 20 === 7) {
			// Four communities grow sixfold: 300 to 1,800 for three of them, 150 to 900 for the first.
			const base = i === 7 ? 150 : 300;
			for (let q = 0; q < 3; q++) {
				add(id, 2024, 2 + q * 4, base / 3);
				add(id, 2025, 1 + q * 5, base * 2);
			}
			continue;
		}
		const tiny = rand() < 0.3;
		const size = tiny ? randInt(rand, 1, 6) : randInt(rand, 20, 400);
		const start = rand() < 0.2 ? randInt(rand, 6, 30) : 0;
		const silentYear = rand() < 0.12 ? 2024 : 0;
		const trend = tiny ? 1 + rand() * 4 : 0.7 + rand();
		for (let m = start; m < 36; m++) {
			const year = 2023 + Math.floor(m / 12);
			if (year === silentYear || rand() < 0.15) continue;
			const level = year === 2025 ? size * trend : size;
			add(id, year, (m % 12) + 1, Math.max(1, Math.round(level * (0.85 + rand() * 0.3))));
		}
	}
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return (
		`INSERT INTO communities VALUES\n${communities.join(',\n')};\n` +
		`INSERT INTO community_monthly_posts VALUES\n${rows.join(',\n')};\n`
	);
}

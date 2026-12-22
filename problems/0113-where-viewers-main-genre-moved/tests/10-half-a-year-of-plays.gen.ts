// Generated test: 180 viewers and about 3,300 plays from December 2024 to July 2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Half a year of plays';
export const checks =
	'About 3,300 plays by 180 viewers, with stops, late starts, unknown and zero watch times, plays outside the two quarters and many genres tied on watch time: catches lost viewers, viewers counted twice and wrong main genres at scale.';

const GENRES = ['drama', 'comedy', 'thriller', 'documentary', 'animation', 'sci_fi'] as const;
const ADJECTIVES = ['Quiet', 'Borrowed', 'Crooked', 'Winter', 'Silver'] as const;
const NOUNS = ['Harbour', 'Ladder', 'Orchard', 'Signal', 'Kitchen', 'Meridian'] as const;

export default function generate(): string {
	const rand = seededRandom(113_2025);
	const titles = Array.from({ length: 30 }, (_, i) => ({
		id: 500 + i,
		genre: GENRES[i % GENRES.length],
		name: `${ADJECTIVES[i % ADJECTIVES.length]} ${NOUNS[Math.floor(i / ADJECTIVES.length)]}`
	}));
	const windows = [
		[Date.UTC(2024, 11, 1), Date.UTC(2025, 0, 1), 0.3],
		[Date.UTC(2025, 0, 1), Date.UTC(2025, 3, 1), 0.9],
		[Date.UTC(2025, 3, 1), Date.UTC(2025, 6, 1), 0.8],
		[Date.UTC(2025, 6, 1), Date.UTC(2025, 7, 1), 0.3]
	] as const;
	const plays: string[] = [];
	for (let viewer = 1; viewer <= 180; viewer++) {
		let favourite = pick(rand, GENRES);
		for (const [from, to, chance] of windows) {
			if (rand() > chance) continue; // away for this stretch
			if (rand() < 0.45) favourite = pick(rand, GENRES);
			const count = randInt(rand, 2, 14);
			for (let k = 0; k < count; k++) {
				const pool = rand() < 0.5 ? titles.filter((t) => t.genre === favourite) : titles;
				const at = new Date(randInt(rand, from / 1000, to / 1000 - 1) * 1000);
				const r = rand();
				// Round lengths make ties common.
				const seconds = r < 0.07 ? 'NULL' : r < 0.12 ? 0 : r < 0.7 ? randInt(rand, 1, 4) * 900 : randInt(rand, 60, 6000);
				plays.push(`${viewer}, ${pick(rand, pool).id}, '${pgTimestamp(at)}', ${seconds}`);
			}
		}
	}
	for (let i = plays.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[plays[i], plays[j]] = [plays[j], plays[i]];
	}
	return (
		`INSERT INTO titles VALUES\n${titles.map((t) => `(${t.id}, '${t.name}', '${t.genre}')`).join(',\n')};\n` +
		`INSERT INTO plays VALUES\n${plays.map((p, i) => `(${i + 1}, ${p})`).join(',\n')};\n`
	);
}

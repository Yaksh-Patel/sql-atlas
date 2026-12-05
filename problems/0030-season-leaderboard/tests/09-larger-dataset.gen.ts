// Generated test: three seasons of score-attack runs for 80 players (about 1,000 runs), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Three seasons of runs for 80 players, with many tied bests: catches ranking runs, wrong ranking functions and the wrong season.';

const SEASONS = [
	{ id: 2502, start: Date.UTC(2025, 3, 1) },
	{ id: 2503, start: Date.UTC(2025, 6, 1) },
	{ id: 2504, start: Date.UTC(2025, 9, 1) },
] as const;

export default function generate(): string {
	const rand = seededRandom(20251206);
	const rows: string[] = [];
	const ids = new Set<number>();
	for (let player = 3001; player <= 3080; player++) {
		const skill = randInt(rand, 30, 200); // a player's typical score, in units of 500 points
		for (const season of SEASONS) {
			const runs = rand() < 0.2 ? 0 : randInt(rand, 1, 6);
			for (let k = 0; k < runs; k++) {
				let id: number;
				do id = randInt(rand, 1, 999_999);
				while (ids.has(id));
				ids.add(id);
				const points = Math.max(0, skill + randInt(rand, -25, 25)) * 500;
				const t = new Date(season.start + randInt(rand, 0, 91 * 86_400 - 1) * 1000);
				rows.push(`(${id}, ${player}, ${season.id}, ${points}, '${pgTimestamp(t)}')`);
			}
		}
	}
	return `INSERT INTO scores VALUES\n${rows.join(',\n')};\n`;
}

// Generated test: five months of arena matches for 60 players (1,000 matches, about 3,000 player rows), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Five months of matches for 60 players across three seasons, with draws, early exits and matches at the season boundaries: catches wrong grain, the wrong season and slow approaches.';

const FIRST_PLAYER = 3001;
const PLAYERS = 60;
const MATCHES = 1000;
const START = Date.UTC(2025, 2, 1); // 1 March 2025, in season 2501
const MINUTES = 153 * 24 * 60; // to 1 August 2025, in season 2503
const BOUNDARIES = [Date.UTC(2025, 3, 1), Date.UTC(2025, 6, 1)]; // 2502 starts_at and ends_at

export default function generate(): string {
	const rand = seededRandom(20251207);
	// A wide spread of skill, so the strongest players put together real streaks.
	const skill = Array.from({ length: PLAYERS }, () => 0.3 + rand() ** 3 * 6);
	const matches: string[] = [];
	const rows: string[] = [];
	for (let i = 0; i < MATCHES; i++) {
		const id = 800001 + i; // ids are not in time order: start times are drawn at random
		const t = i < 6 ? BOUNDARIES[i % 2] : START + randInt(rand, 0, MINUTES - 1) * 60_000;
		matches.push(`(${id}, '${pgTimestamp(new Date(t))}')`);

		const size = randInt(rand, 2, 4);
		const seated: number[] = [];
		while (seated.length < size) {
			const p = randInt(rand, 0, PLAYERS - 1);
			if (!seated.includes(p)) seated.push(p);
		}
		const drawn = rand() < 0.1;
		let winner = -1;
		if (!drawn) {
			let roll = rand() * seated.reduce((sum, p) => sum + skill[p], 0);
			for (const p of seated) {
				roll -= skill[p];
				if (roll <= 0) {
					winner = p;
					break;
				}
			}
			if (winner < 0) winner = seated[seated.length - 1];
		}
		for (const p of seated) {
			let result: string;
			if (p === winner) result = 'win';
			else if (rand() < 0.07) result = 'left_early';
			else result = drawn ? 'draw' : 'loss';
			rows.push(`(${id}, ${FIRST_PLAYER + p}, '${result}')`);
		}
	}
	return [
		`INSERT INTO seasons VALUES`,
		`    (2501, '2025-01-01 00:00:00', '2025-04-01 00:00:00'),`,
		`    (2502, '2025-04-01 00:00:00', '2025-07-01 00:00:00'),`,
		`    (2503, '2025-07-01 00:00:00', '2025-10-01 00:00:00');`,
		``,
		`INSERT INTO matches VALUES\n${matches.join(',\n')};`,
		``,
		`INSERT INTO match_players VALUES\n${rows.join(',\n')};`,
		``
	].join('\n');
}

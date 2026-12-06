// Generated test: 65 players, eight maps (six in rotation) and 1,000 matches (about 3,000 player rows), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'A thousand matches on six rotation maps and two retired ones, with custom lobbies and players who never played: catches counting matches instead of maps, a fixed target and wrong grain at scale.';

const FIRST_PLAYER = 3001;
const PLAYERS = 60; // 3001–3060 play; 3061–3065 have no matches
const MAPS = [
	[1, 'Saltmarsh Docks', true],
	[2, 'Cinder Quarry', true],
	[3, 'Frostvault', true],
	[4, 'Old Mill', true],
	[5, 'Brackenfold', true],
	[6, 'Glasshouse', true],
	[7, 'Hollow Spire', false],
	[8, 'Ferrous Yard', false]
] as const;
const MATCHES = 1000;
const MODES = ['ranked', 'casual'] as const;

export default function generate(): string {
	const rand = seededRandom(43062026);
	// Each player only queues for some maps, so only some of them cover the whole rotation.
	const likes: number[][] = Array.from({ length: PLAYERS }, () => MAPS.map(([id, , live]) => (live ? rand() < 0.78 : rand() < 0.5) ? id : 0).filter((id) => id > 0));
	const players = Array.from({ length: PLAYERS + 5 }, (_, i) => `(${FIRST_PLAYER + i}, 'player${FIRST_PLAYER + i}')`);
	const matches: string[] = [];
	const rows: string[] = [];
	for (let i = 0; i < MATCHES; i++) {
		const id = 800001 + i;
		const roll = rand();
		let map: number | null;
		let t: number;
		if (roll < 0.05) {
			map = null; // custom lobby on a player-built level
			t = Date.UTC(2025, 0, 1) + randInt(rand, 0, 300 * 1440) * 60_000;
		} else if (roll < 0.13) {
			map = randInt(rand, 7, 8); // retired maps were played in 2024
			t = Date.UTC(2024, 0, 1) + randInt(rand, 0, 300 * 1440) * 60_000;
		} else {
			map = randInt(rand, 1, 6);
			t = Date.UTC(2025, 0, 1) + randInt(rand, 0, 300 * 1440) * 60_000;
		}
		const mode = map === null ? 'custom' : rand() < 0.1 ? 'custom' : MODES[randInt(rand, 0, 1)];
		matches.push(`(${id}, ${map ?? 'NULL'}, '${mode}', '${pgTimestamp(new Date(t))}')`);

		const eligible = [...Array(PLAYERS).keys()].filter((p) => map === null || likes[p].includes(map));
		const size = Math.min(randInt(rand, 2, 4), eligible.length);
		const seated: number[] = [];
		while (seated.length < size) {
			const p = eligible[randInt(rand, 0, eligible.length - 1)];
			if (!seated.includes(p)) seated.push(p);
		}
		const winner = rand() < 0.1 ? -1 : seated[randInt(rand, 0, seated.length - 1)];
		for (const p of seated) {
			const result = p === winner ? 'win' : rand() < 0.07 ? 'left_early' : winner < 0 ? 'draw' : 'loss';
			rows.push(`(${id}, ${FIRST_PLAYER + p}, '${result}')`);
		}
	}
	return [
		`INSERT INTO players VALUES\n${players.join(',\n')};`,
		``,
		`INSERT INTO maps VALUES\n${MAPS.map(([id, n, live]) => `(${id}, '${n}', ${live})`).join(',\n')};`,
		``,
		`INSERT INTO matches VALUES\n${matches.join(',\n')};`,
		``,
		`INSERT INTO match_players VALUES\n${rows.join(',\n')};`,
		``
	].join('\n');
}

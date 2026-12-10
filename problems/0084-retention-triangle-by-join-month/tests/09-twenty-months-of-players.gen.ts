// Generated test: about 700 players joining from January 2024 to August 2025 and their sessions (1–4 a month when active), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Twenty months of players';
export const checks =
	'About 700 players joining from January 2024 to mid-August 2025 (cut-off 19 August), with several sessions a month, sessions across month ends, linked guest sessions before joining, players who never played and unlinked guest sessions: catches the wrong grain, year-end month counts, partial months and slow approaches at scale.';

const DAY = 86_400_000;
const FIRST = Date.UTC(2024, 0, 1);
const END = Date.UTC(2025, 7, 19, 21, 0, 0); // the latest session starts exactly here
const SYLLABLES = ['ash', 'moss', 'fern', 'ember', 'tide', 'gale', 'rook', 'wren', 'flint', 'pip', 'dusk', 'brine', 'lark', 'thorn'];
// Chance that a player is active in month k after joining (k = 0, 1, 2, …).
const ACTIVE = [0.8, 0.5, 0.4, 0.35, 0.3, 0.25];

const monthStart = (t: number, add = 0) => {
	const d = new Date(t);
	return Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + add, 1);
};

export default function generate(): string {
	const rand = seededRandom(84_2025);
	const players: string[] = [];
	const sessions: string[] = [];
	const at = (from: number, to: number) => from + Math.floor((rand() * (to - from)) / 1000) * 1000;
	const session = (player: number | null, start: number) => {
		const end = start + randInt(rand, 5, 150) * 60_000;
		sessions.push(`${player ?? 'NULL'}, '${pgTimestamp(new Date(start))}', '${pgTimestamp(new Date(end))}'`);
	};

	for (let i = 0; i < 700; i++) {
		const player = 3001 + i;
		const joined = at(FIRST, END - DAY);
		const handle = `${SYLLABLES[randInt(rand, 0, SYLLABLES.length - 1)]}${SYLLABLES[randInt(rand, 0, SYLLABLES.length - 1)]}${player}`;
		players.push(`(${player}, '${handle}', '${pgTimestamp(new Date(joined))}')`);

		// Some guests played before making an account; those sessions are linked to the player.
		if (rand() < 0.12) {
			for (let g = randInt(rand, 1, 3); g > 0; g--) session(player, joined - randInt(rand, 600, 40 * 86_400) * 1000);
		}
		if (rand() < 0.08) continue; // made an account and never played
		for (let k = 0; ; k++) {
			const from = k === 0 ? joined : monthStart(joined, k);
			if (from >= END) break;
			const to = Math.min(monthStart(joined, k + 1), END);
			if (rand() >= ACTIVE[Math.min(k, ACTIVE.length - 1)]) continue;
			for (let n = randInt(rand, 1, 4); n > 0; n--) {
				// Now and then a session starts in the last minutes of the month and runs into the next.
				const start = rand() < 0.05 && to - from > 3_600_000 ? to - randInt(rand, 60, 1_800) * 1000 : at(from, to);
				session(player, start);
			}
		}
	}
	// Unlinked guest sessions, and one exactly at the cut-off.
	for (let g = 0; g < 150; g++) session(null, at(FIRST, END));
	session(null, END);

	// Shuffle, then number: session ids say nothing about time.
	for (let i = sessions.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[sessions[i], sessions[j]] = [sessions[j], sessions[i]];
	}
	const rows = sessions.map((s, i) => `(${50001 + i}, ${s})`);
	return [
		`INSERT INTO players VALUES\n${players.join(',\n')};`,
		``,
		`INSERT INTO sessions VALUES\n${rows.join(',\n')};`,
		``
	].join('\n');
}

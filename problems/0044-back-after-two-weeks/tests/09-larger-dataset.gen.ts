// Generated test: 36 players over 16 months (about 2,500 sessions), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Sixteen months of sessions for 36 players, with breaks of every length, several sessions on some days and ids out of time order: catches wrong grain, timestamp gaps and the year filter at scale.';

const FIRST_PLAYER = 3001;
const PLAYERS = 36;
const DAY = 86_400_000;
const START = Date.UTC(2023, 10, 1); // 1 November 2023
const END = Date.UTC(2025, 1, 28); // 28 February 2025

export default function generate(): string {
	const rand = seededRandom(44062026);
	const sessions: { player: number; start: number; minutes: number }[] = [];
	for (let p = 0; p < PLAYERS; p++) {
		let day = START + randInt(rand, 0, 200) * DAY;
		while (day < END) {
			for (let k = rand() < 0.35 ? randInt(rand, 2, 4) : 1; k > 0; k--) {
				// Evenings mostly, with some sessions just after midnight and some late at night.
				const minute = rand() < 0.15 ? randInt(rand, 0, 120) : randInt(rand, 8 * 60, 23 * 60 + 59);
				sessions.push({ player: FIRST_PLAYER + p, start: day + minute * 60_000, minutes: randInt(rand, 5, 150) });
			}
			const roll = rand();
			const gap = roll < 0.5 ? randInt(rand, 1, 3) : roll < 0.75 ? randInt(rand, 4, 12) : roll < 0.87 ? randInt(rand, 13, 15) : randInt(rand, 16, 50);
			day += gap * DAY;
		}
	}
	// Session ids are handed out in a shuffled order, so they are not in time order.
	const ids = sessions.map((_, i) => 50001 + i);
	for (let i = ids.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[ids[i], ids[j]] = [ids[j], ids[i]];
	}
	const rows = sessions.map(
		(s, i) => `(${ids[i]}, ${s.player}, '${pgTimestamp(new Date(s.start))}', '${pgTimestamp(new Date(s.start + s.minutes * 60_000))}')`
	);
	return `INSERT INTO sessions VALUES\n${rows.join(',\n')};\n`;
}

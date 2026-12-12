// Generated test: 40 ladder cups of 4 to 48 entrants (about 1,000 entries, a fifth withdrawn), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A season of cups';
export const checks =
	'Forty cups of 4 to 48 entrants with about a fifth withdrawn, odd and even fields side by side and player ids unrelated to seeds: catches pairing by seed number, lost byes, pairs across cups and withdrawn players at scale.';

const CUPS = 40;
const FIRST_CUP = 1001;
const PLAYERS = 3000; // player ids 3001 to 6000
const START = Date.UTC(2025, 1, 22, 12); // 22 February 2025, a Saturday (the last cup still ends in 2025)

export default function generate(): string {
	const rand = seededRandom(20251210);
	const rows: string[] = [];
	for (let c = 0; c < CUPS; c++) {
		const cup = FIRST_CUP + c;
		const size = randInt(rand, 4, 48);
		const players = new Set<number>();
		while (players.size < size) players.add(3001 + randInt(rand, 0, PLAYERS - 1));
		const ids = [...players];
		const cupStart = START + c * 7 * 86_400_000;
		for (let s = 0; s < size; s++) {
			const withdrawn = rand() < 0.2;
			const at = withdrawn ? `'${pgTimestamp(new Date(cupStart - randInt(rand, 10, 4000) * 60_000))}'` : 'NULL';
			rows.push(`(${cup}, ${ids[s]}, ${s + 1}, ${at})`);
		}
	}
	// Insert in a shuffled order so nothing relies on the physical order of rows.
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO tournament_entries VALUES\n${rows.join(',\n')};\n`;
}

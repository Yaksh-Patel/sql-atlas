// Generated test: 700 arena matches over three weeks (about 2,400 player rows), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three weeks of matches';
export const checks =
	'Three weeks of matches in six modes for 60 players, with replays, matches across midnight, early leavers and a few still going on: catches a wrong grain and wrong counts at scale.';

const MATCHES = 700;
const PLAYERS = 60;
const START = Date.UTC(2025, 5, 1); // 1 June 2025
const MODES = ['ranked', 'ranked', 'ranked', 'casual', 'casual', 'custom', 'duos', 'gem_rush', 'blackout'] as const;

export default function generate(): string {
	const rand = seededRandom(121122026);
	const ids = Array.from({ length: MATCHES }, (_, i) => 801001 + i);
	for (let i = ids.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[ids[i], ids[j]] = [ids[j], ids[i]];
	}
	const matches: string[] = [];
	const players: string[] = [];
	for (const id of ids) {
		const start = START + randInt(rand, 0, 21 * 24 * 60 - 1) * 60_000;
		const going = rand() < 0.02;
		const end = going ? 'NULL' : `'${pgTimestamp(new Date(start + randInt(rand, 5, 40) * 60_000))}'`;
		matches.push(`(${id}, '${pick(rand, MODES)}', '${pgTimestamp(new Date(start))}', ${end})`);
		// Low player numbers play more often.
		const inMatch = new Set<number>();
		while (inMatch.size < 4) inMatch.add(3001 + Math.floor(PLAYERS * rand() * rand()));
		let first = true;
		for (const p of inMatch) {
			if (rand() < 0.12) continue; // an empty seat
			const result = going ? 'NULL' : rand() < 0.1 ? "'left_early'" : first ? "'win'" : "'loss'";
			if (result === "'win'") first = false;
			players.push(`(${id}, ${p}, ${result})`);
		}
	}
	return `INSERT INTO matches VALUES\n${matches.join(',\n')};\n\nINSERT INTO match_players VALUES\n${players.join(',\n')};\n`;
}

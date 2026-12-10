// Generated test: 30 guilds and about 600 members, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Thirty guilds of 2 to 40 members, with many ties, members on 0 XP and new members with no XP: catches a missing PARTITION BY, the wrong ranking function and NULLs sorted first at scale.';

export default function generate(): string {
	const rand = seededRandom(54092026);
	const start = Date.UTC(2025, 6, 1);
	const rows: string[] = [];
	let player = 3001;
	for (let guild = 1; guild <= 30; guild++) {
		const size = randInt(rand, 2, 40);
		for (let k = 0; k < size; k++) {
			const roll = rand();
			let xp: string;
			if (roll < 0.08) xp = 'NULL';
			else if (roll < 0.12) xp = '0';
			else xp = String(randInt(rand, 1, 60) * 50); // multiples of 50, so ties are common
			const joined = pgTimestamp(new Date(start + randInt(rand, 0, 91 * 86_400 - 1) * 1000));
			rows.push(`(${player++}, ${guild}, ${xp}, '${joined}')`);
		}
	}
	return `INSERT INTO guild_members VALUES\n${rows.join(',\n')};\n`;
}

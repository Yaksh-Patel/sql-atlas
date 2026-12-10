// Generated test: 150 matches and about 3,500 log lines, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'150 four-player matches with weapons, assists, falls, chat about eliminations, cut-off lines and handles in mixed case: catches loose parsing, case-sensitive handles and wrong credits at scale.';

const HANDLES = ['Vex_7', 'Moss', 'Kito', 'Wren_3', 'Tallow', 'Quillon', 'Brask_22', 'Ochre', 'Juniper', 'Drift', 'Cask', 'Sablewing', 'Ember_5', 'Rook_44', 'Nimbletoe', 'Fennel_9'];
const WEAPONS = ['bow', 'axe', 'spear', 'crossbow', 'frost bow', 'throwing axe', 'war hammer', 'long handled scythe'];
const HAZARDS = ['lava', 'spikes'];
const CHAT = ['gg', 'nice shot', 'lag again', 'who has the bow', 'so close', 'rematch?'];

const clock = (s: number) => `[${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}]`;

export default function generate(): string {
	const rand = seededRandom(61092026);
	// The log writes handles as typed: usually as registered, sometimes all lower or upper case.
	const typed = (h: string) => {
		const r = rand();
		if (r < 0.15) return h.toLowerCase();
		if (r < 0.2) return h.toUpperCase();
		return h;
	};
	const rows: string[] = [];
	for (let m = 0; m < 150; m++) {
		const match = 800001 + m;
		const seated: string[] = [];
		while (seated.length < 4) {
			const h = pick(rand, HANDLES);
			if (!seated.includes(h)) seated.push(h);
		}
		const lines: string[] = ['[00:00] match start'];
		let t = 0;
		const events = randInt(rand, 0, 30);
		for (let e = 0; e < events; e++) {
			t += randInt(rand, 5, 25);
			const others = [...seated];
			const killer = others.splice(randInt(rand, 0, 3), 1)[0];
			const victim = others.splice(randInt(rand, 0, 2), 1)[0];
			const assister = others[randInt(rand, 0, 1)];
			const roll = rand();
			if (roll < 0.06) {
				const hazard = rand() < 0.5 ? ` with ${pick(rand, HAZARDS)}` : '';
				lines.push(`${clock(t)} ${typed(killer)} eliminated ${typed(killer)}${hazard}`);
			} else if (roll < 0.16) {
				const msg = rand() < 0.5 ? pick(rand, CHAT) : `${rand() < 0.5 ? 'lol ' : ''}${typed(killer)} eliminated ${rand() < 0.5 ? 'me' : typed(victim)}`;
				lines.push(`${clock(t)} ${typed(victim)}: ${msg}`);
			} else if (roll < 0.22) {
				// Cut off inside the assist, inside "with", or inside "eliminated": never a complete kill line.
				const cut = randInt(rand, 0, 2);
				if (cut === 0) lines.push(`${clock(t)} ${typed(killer)} eliminated ${typed(victim)} (assist: ${assister.slice(0, 2)}`);
				else if (cut === 1) lines.push(`${clock(t)} ${typed(killer)} eliminated ${typed(victim)} wi`);
				else lines.push(`${clock(t)} ${typed(killer)} elimin`);
			} else {
				const weapon = rand() < 0.55 ? ` with ${pick(rand, WEAPONS)}` : '';
				const assist = rand() < 0.4 ? ` (assist: ${typed(assister)})` : '';
				lines.push(`${clock(t)} ${typed(killer)} eliminated ${typed(victim)}${weapon}${assist}`);
			}
		}
		lines.push(`${clock(Math.max(t + 30, 300))} match end`);
		lines.forEach((l, i) => rows.push(`(${match}, ${i + 1}, '${l}')`));
	}
	return `INSERT INTO match_log VALUES\n${rows.join(',\n')};\n`;
}

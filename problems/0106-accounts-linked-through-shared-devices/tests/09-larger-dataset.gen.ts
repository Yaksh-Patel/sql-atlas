// Generated test: about 900 accounts and 1,500 device logins (shared consoles, chains, rings, groups bridged together and many accounts on their own), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 900 accounts with ids in no particular order: shared consoles of up to six accounts, chains of up to fifteen, rings of up to twelve, groups joined by a later link, and several hundred accounts that share nothing: catches the wrong grain, long paths and slow approaches at scale.';

const FIRST = Date.UTC(2024, 0, 1);
const LAST = Date.UTC(2025, 11, 31);

export default function generate(): string {
	const rand = seededRandom(106_2025);

	// Account ids 3001… handed out in shuffled order, so a group's smallest id can be anywhere in it.
	const ids = Array.from({ length: 900 }, (_, i) => 3001 + i);
	for (let i = ids.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[ids[i], ids[j]] = [ids[j], ids[i]];
	}
	let next = 0;
	const take = (n: number) => ids.slice(next, (next += n));

	const usedDevices = new Set<string>();
	const device = () => {
		for (;;) {
			const d = `dv-${randInt(rand, 0, 0xffffff).toString(16).padStart(6, '0')}`;
			if (!usedDevices.has(d)) {
				usedDevices.add(d);
				return d;
			}
		}
	};
	const logins = new Map<string, string>(); // "player|device" → row, so the primary key holds
	const login = (player: number, dev: string) => {
		const key = `${player}|${dev}`;
		if (logins.has(key)) return;
		const at = FIRST + Math.floor((rand() * (LAST - FIRST)) / 60_000) * 60_000;
		logins.set(key, `(${player}, '${dev}', '${pgTimestamp(new Date(at))}')`);
	};
	const share = (a: number, b: number) => {
		const d = device();
		login(a, d);
		login(b, d);
		return d;
	};
	const groups: number[][] = [];

	// Shared consoles: 2 to 6 accounts on one device, some pairs also on a second device.
	for (let g = 0; g < 35; g++) {
		const members = take(randInt(rand, 2, 6));
		const d = device();
		for (const m of members) login(m, d);
		if (rand() < 0.4) share(members[0], members[1]);
		groups.push(members);
	}
	// Chains of 3 to 15 accounts, each sharing one device with the next.
	for (let g = 0; g < 15; g++) {
		const members = take(randInt(rand, 3, 15));
		for (let i = 1; i < members.length; i++) share(members[i - 1], members[i]);
		groups.push(members);
	}
	// Rings of 4 to 12 accounts.
	for (let g = 0; g < 8; g++) {
		const members = take(randInt(rand, 4, 12));
		for (let i = 0; i < members.length; i++) share(members[i], members[(i + 1) % members.length]);
		groups.push(members);
	}
	// A few later links join two existing groups into one.
	for (let k = 0; k < 6; k++) {
		const a = groups[randInt(rand, 0, groups.length - 1)];
		const b = groups[randInt(rand, 0, groups.length - 1)];
		share(a[randInt(rand, 0, a.length - 1)], b[randInt(rand, 0, b.length - 1)]);
	}
	// Personal devices for some linked accounts, and the rest of the accounts on their own.
	for (const g of groups) for (const m of g) if (rand() < 0.4) login(m, device());
	while (next < ids.length) {
		const [m] = take(1);
		for (let n = randInt(rand, 1, 3); n > 0; n--) login(m, device());
	}

	const rows = [...logins.values()];
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO device_logins VALUES\n${rows.join(',\n')};\n`;
}

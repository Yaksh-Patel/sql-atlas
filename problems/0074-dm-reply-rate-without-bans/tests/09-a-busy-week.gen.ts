// Generated test: a busy week of direct messages between 300 members, about 30 of them banned at some point, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A busy week';
export const checks = 'About 4,000 messages from 3 to 13 May 2025 between 300 members, with spammers banned before, during and after the week, backdated bans, messages to banned accounts, reply chains and messages answered several times: catches ban, window, NULL and rounding mistakes at scale.';

const WORDS = ['moss', 'fern', 'quilt', 'kiln', 'loom', 'seed', 'herb', 'clay', 'jam', 'bark', 'reed', 'wren'];
const SECOND = 1000;
const DAY = 86_400_000;

interface Msg {
	id: number;
	sender: number;
	recipient: number;
	at: number;
}

export default function generate(): string {
	const rand = seededRandom(74122026);
	const start = Date.UTC(2025, 4, 3); // 3 May 2025, two days before the week
	const end = Date.UTC(2025, 4, 14); // 14 May 2025
	const users: string[] = [];
	const banned = new Map<number, number>();
	for (let u = 4001; u <= 4300; u++) {
		const handle = `${WORDS[u % WORDS.length]}_${WORDS[(u * 7) % WORDS.length]}${u - 4000}`;
		let ban: number | null = null;
		if (u % 10 === 3) {
			// A tenth of the accounts get banned: some before the week, most during it, some long after.
			const r = rand();
			if (r < 0.25) ban = Date.UTC(2025, 3, randInt(rand, 1, 30), randInt(rand, 0, 23));
			else if (r < 0.75) ban = start + randInt(rand, 0, 10 * 24 * 4) * 15 * 60 * SECOND;
			else ban = Date.UTC(2025, 5, randInt(rand, 1, 30), randInt(rand, 0, 23));
			banned.set(u, ban);
		}
		users.push(`(${u}, '${handle}', ${ban === null ? 'NULL' : `'${pgTimestamp(new Date(ban))}'`})`);
	}
	const msgs: Msg[] = [];
	const rows: string[] = [];
	let id = 1200001;
	const send = (sender: number, recipient: number, at: number, replyTo: number | null) => {
		msgs.push({ id, sender, recipient, at });
		rows.push(`(${id}, ${sender}, ${recipient}, '${pgTimestamp(new Date(at))}', ${replyTo ?? 'NULL'})`);
		id++;
	};
	// Messages in time order: new conversations, and replies to a recent message from its recipient.
	let at = start;
	while (at < end && rows.length < 4200) {
		at += randInt(rand, 1, 420) * SECOND;
		// Some messages land exactly on a ban moment or on midnight, to test the boundaries.
		const r = rand();
		if (r < 0.03) {
			const due = [...banned.entries()].find(([, ban]) => ban > at && ban <= at + 6 * 3_600_000);
			if (due) {
				at = due[1];
				const [u] = due;
				send(u, 4001 + ((u - 4001 + randInt(rand, 1, 299)) % 300), at, null);
				continue;
			}
		}
		// Close to midnight, sometimes land exactly on it.
		if (r < 0.3 && Math.ceil(at / DAY) * DAY - at < 900 * SECOND) at = Math.ceil(at / DAY) * DAY;
		if (msgs.length > 20 && rand() < 0.45) {
			const m = msgs[msgs.length - 1 - randInt(rand, 0, Math.min(60, msgs.length - 1))];
			send(m.recipient, m.sender, at, m.id);
		} else {
			const sender = 4001 + randInt(rand, 0, 299);
			let recipient = 4001 + randInt(rand, 0, 299);
			if (recipient === sender) recipient = recipient === 4300 ? 4001 : recipient + 1;
			send(sender, recipient, at, null);
		}
	}
	return `INSERT INTO users VALUES\n${users.join(',\n')};\n` + `INSERT INTO direct_messages VALUES\n${rows.join(',\n')};\n`;
}

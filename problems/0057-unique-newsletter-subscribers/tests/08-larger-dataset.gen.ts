// Generated test: about 2,000 newsletter signups from 700 people over two months, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 2,000 signups from 700 people, typed with random case, padding and +tags, some at the same minute, plus blank emails: catches each normalisation and first-source slip at scale.';

const LOCALS = ['ana', 'ben', 'cara', 'dev', 'eli', 'finn', 'grace', 'hana', 'ivo', 'june', 'kofi', 'lena', 'milo', 'nadia', 'otto', 'pia', 'raj', 'sofia', 'theo', 'uma'];
const DOMAINS = ['leafmail.example', 'post.example', 'inbox.example', 'greenhouse.example', 'mailbox.example'];
const SOURCES = ['footer', 'checkout', 'popup', 'quiz'];
const TAGS = ['deals', 'news', 'spring', 'bulbs', 'herbs', 'x1'];
const BLANKS = ['NULL', "''", "'   '", "' '"];

/** One way of typing the address: random case, padding and +tag. */
function spell(rand: () => number, local: string, domain: string): string {
	let address = rand() < 0.3 ? `${local}+${pick(rand, TAGS)}@${domain}` : `${local}@${domain}`;
	const c = rand();
	if (c < 0.15) address = address.toUpperCase();
	else if (c < 0.3) address = address.charAt(0).toUpperCase() + address.slice(1);
	const p = rand();
	if (p < 0.08) address = ` ${address}`;
	else if (p < 0.16) address = `${address}  `;
	return `'${address}'`;
}

export default function generate(): string {
	const rand = seededRandom(57202612);
	const start = Date.UTC(2025, 3, 1); // 1 April 2025
	const people: { local: string; domain: string }[] = [];
	for (let i = 0; i < 700; i++) {
		// Locals repeat across domains, and some get a number so there are enough distinct people.
		const base = pick(rand, LOCALS);
		const local = rand() < 0.7 ? `${base}${randInt(rand, 1, 25)}` : base;
		people.push({ local, domain: pick(rand, DOMAINS) });
	}
	const rows: string[] = [];
	let minute = 0;
	let person = people[0];
	for (let id = 1; id <= 2000; id++) {
		// About 6% of signups repeat the previous person at the same minute through another form,
		// so same-moment ties happen; the rest are a random person at a random minute.
		if (id === 1 || rand() >= 0.06) {
			minute = randInt(rand, 0, 61 * 1440 - 1);
			person = pick(rand, people);
		}
		const at = pgTimestamp(new Date(start + minute * 60_000));
		const email = rand() < 0.04 ? pick(rand, BLANKS) : spell(rand, person.local, person.domain);
		rows.push(`(${id}, ${email}, '${pick(rand, SOURCES)}', '${at}')`);
	}
	return `INSERT INTO newsletter_signups VALUES\n${rows.join(',\n')};\n`;
}

// Generated test: 6 clinics and about 900 people, many registered more than once, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'About 1,500 registrations at 6 clinics with every kind of variant spelling and some missing emails.';

const FIRST = ['amara', 'ben', 'chloe', 'dev', 'elif', 'finn', 'gita', 'hugo', 'isla', 'jonas', 'keiko', 'leon', 'maya', 'nico', 'olu', 'pia'];
const LAST = ['adeyemi', 'brandt', 'castillo', 'dubois', 'eriksen', 'fujita', 'gallo', 'hart', 'iqbal', 'jensen', 'kovacs', 'lund'];
const DOMAINS = ['example.com', 'example.org', 'example.net'];

/** A front-desk spelling of the address: random capitals and stray spaces at either end. */
function variant(rand: () => number, email: string): string {
	let s = email;
	const r = rand();
	if (r < 0.2) s = s.toUpperCase();
	else if (r < 0.45) s = s.replace(/(^|\.)([a-z])/g, (_, dot: string, ch: string) => dot + ch.toUpperCase());
	if (rand() < 0.3) s = ' '.repeat(randInt(rand, 1, 2)) + s;
	if (rand() < 0.3) s = s + ' '.repeat(randInt(rand, 1, 2));
	return s;
}

export default function generate(): string {
	const rand = seededRandom(61206);
	const start = Date.UTC(2023, 0, 1, 8, 0);
	const rows: string[] = [];
	let id = 1000;
	for (let person = 0; person < 900; person++) {
		const email = `${pick(rand, FIRST)}.${pick(rand, LAST)}${person}@${pick(rand, DOMAINS)}`;
		const clinic = randInt(rand, 1, 6);
		for (let k = rand() < 0.4 ? randInt(rand, 2, 3) : 1; k > 0; k--) {
			const at = new Date(start + randInt(rand, 0, 1000) * 86_400_000 + randInt(rand, 0, 40) * 900_000);
			const value = rand() < 0.06 ? 'NULL' : `'${variant(rand, email)}'`;
			// One registration in ten is at a second clinic.
			const where = rand() < 0.1 ? randInt(rand, 1, 6) : clinic;
			rows.push(`(${id++}, ${where}, ${value}, '${pgTimestamp(at)}')`);
		}
	}
	return `INSERT INTO patients VALUES\n${rows.join(',\n')};\n`;
}

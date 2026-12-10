// Generated test: about 1,200 applicant records for about 900 people, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A year of applications';
export const checks = 'About 1,200 records for about 900 people over 2025: repeat applicants with emails in mixed case and with stray spaces, missing and blank emails, empty and all-spaces fields, and records from shared import batches: catches the wrong survivor, missing normalisation and blank emails merged at scale.';

const FIRST = ['Ana', 'Ben', 'Chidi', 'Dana', 'Ellis', 'Farah', 'Gil', 'Hollis', 'Ivo', 'Juno', 'Kit', 'Lior', 'Mina', 'Nell', 'Orrin', 'Pia'];
const LAST = ['Ruiz', 'Okoro', 'Eze', 'Whitfield', 'Kerr', 'Siddiqui', 'Navarro', 'Grant', 'Marchetti', 'Achebe', 'Lowery', 'Takeda'];
const DOMAINS = ['postbox.example', 'inbox.example', 'mail.example', 'fastmail.example'];
// Import batches load many records at one timestamp, so ties on created_at are common.
const BATCHES = [Date.UTC(2025, 0, 6), Date.UTC(2025, 3, 7), Date.UTC(2025, 6, 7), Date.UTC(2025, 9, 6)];
const YEAR = Date.UTC(2025, 0, 1);

/** An optional field: missing, empty, all spaces, or filled in. */
function optional(rand: () => number, value: string): string {
	const r = rand();
	if (r < 0.35) return 'NULL';
	if (r < 0.43) return "''";
	if (r < 0.48) return "'   '";
	return `'${value}'`;
}

/** The person's email as typed on one form: usually as is, sometimes capitalised or padded. */
function typed(rand: () => number, email: string): string {
	const r = rand();
	if (r < 0.04) return 'NULL';
	if (r < 0.06) return "''";
	if (r < 0.08) return "'  '";
	if (r < 0.2) return `'${email.toUpperCase()}'`;
	if (r < 0.3) return `'${email.charAt(0).toUpperCase()}${email.slice(1)}'`;
	if (r < 0.38) return `' ${email}'`;
	if (r < 0.45) return `'${email}  '`;
	return `'${email}'`;
}

export default function generate(): string {
	const rand = seededRandom(79101226);
	const records: { id: number; row: string }[] = [];
	let id = 10001;
	for (let person = 1; person <= 900; person++) {
		const first = pick(rand, FIRST);
		const last = pick(rand, LAST);
		const email = `${first}.${last}${person}@${pick(rand, DOMAINS)}`.toLowerCase();
		const r = rand();
		const copies = r < 0.75 ? 1 : r < 0.92 ? 2 : randInt(rand, 3, 4);
		for (let k = 0; k < copies; k++) {
			const created = rand() < 0.25 ? pick(rand, BATCHES) : YEAR + randInt(rand, 0, 364 * 24 * 4) * 900_000;
			const phone = optional(rand, `07700 9${String(person).padStart(5, '0')}`);
			const cv = optional(rand, `https://files.example/cv/${id}.pdf`);
			const site = optional(rand, `https://portfolio.example/p${person}`);
			records.push({
				id,
				row: `(${id}, '${first} ${last}', ${typed(rand, email)}, ${phone}, ${cv}, ${site}, '${pgTimestamp(new Date(created))}')`,
			});
			id++;
		}
	}
	// Store the records shuffled, so table order says nothing about id or person.
	for (let i = records.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[records[i], records[j]] = [records[j], records[i]];
	}
	return `INSERT INTO applicants VALUES\n${records.map((r) => r.row).join(',\n')};\n`;
}

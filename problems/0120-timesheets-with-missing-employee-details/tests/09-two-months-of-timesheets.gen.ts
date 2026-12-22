// Generated test: about 320 staff and 2,400 timesheets over eight weeks, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two months of timesheets';
export const checks =
	'About 320 staff and 2,400 timesheets over eight weeks, with a sprinkling of blank details in every form, mistyped numbers and missing numbers.';

const FIRST = ['Maya', 'Tomasz', 'Priya', 'Callum', 'Isabel', 'Owen', 'Hana', 'Aisha', 'Rory', 'Lena', 'Dev', 'Nadia'];
const LAST = ['Okonkwo', 'Reid', 'Fonseca', 'Sato', 'Mensah', 'Hoffmann', 'Malhotra', 'Petrova', 'Park', 'Demir'];
const TITLES = ['Structural engineer', 'CAD technician', 'Design lead', 'Site surveyor', 'Project manager', 'Planner'];
const CENTRES = ['CC-125', 'CC-210', 'CC-220', 'CC-340', 'CC-450'];
const BLANKS = ['NULL', "''", "' '", "'   '"];

export default function generate(): string {
	const rand = seededRandom(120_2025);
	const employees: string[] = [];
	for (let id = 1; id <= 320; id++) {
		const title = rand() < 0.05 ? pick(rand, BLANKS) : `'${pick(rand, TITLES)}'`;
		const centre = rand() < 0.06 ? pick(rand, BLANKS) : `'${pick(rand, CENTRES)}'`;
		employees.push(`(${id}, '${pick(rand, FIRST)} ${pick(rand, LAST)}', ${title}, ${centre})`);
	}
	const sheets: string[] = [];
	for (let week = 0; week < 8; week++) {
		const monday = new Date(Date.UTC(2025, 8, 1 + week * 7)).toISOString().slice(0, 10);
		for (let id = 1; id <= 320; id++) {
			if (rand() < 0.06) continue;
			const roll = rand();
			const typed = roll < 0.01 ? 'NULL' : roll < 0.03 ? String(id + randInt(rand, 4, 9) * 100) : String(id);
			sheets.push(`${typed}, '${monday}', ${(randInt(rand, 10, 84) / 2).toFixed(1)}`);
		}
	}
	const rows = sheets.map((s, i) => `(${3001 + i}, ${s})`);
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO employees VALUES\n${employees.join(',\n')};\n\nINSERT INTO timesheets VALUES\n${rows.join(',\n')};\n`;
}

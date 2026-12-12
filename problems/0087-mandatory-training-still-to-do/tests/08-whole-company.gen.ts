// Generated test: about 300 staff, an 8-course catalogue and some 1,300 completions, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Whole company';
export const checks =
	'About 300 staff (some leavers), three mandatory and five optional courses, repeat completions and contractor rows on most courses: catches NULLs in NOT IN, matching on the wrong key and joins that fan out.';

const FIRST = ['Maya', 'Tomasz', 'Priya', 'Callum', 'Isabel', 'Owen', 'Hana', 'Aisha', 'Rory', 'Lena', 'Dev', 'Nadia', 'George', 'Sun-hee', 'Marcus', 'Elif', 'Kofi', 'Freya'];
const LAST = ['Okonkwo', 'Reid', 'Fonseca', 'Sato', 'Mensah', 'Hoffmann', 'Malhotra', 'Petrova', 'Park', 'Adeleke', 'Demir', 'Moore', 'Boateng', 'Lindqvist', 'Hughes', 'Iqbal'];
const COURSES: [string, string, boolean][] = [
	['HS-101', 'Health and safety at work', true],
	['DP-101', 'Data protection basics', true],
	['EQ-101', 'Equality and inclusion', true],
	['FA-201', 'First aid at work', false],
	['CAD-310', 'Advanced CAD modelling', false],
	['PM-220', 'Project management', false],
	['FIRE-01', 'Fire warden awareness', false],
	['PRES-150', 'Presenting to clients', false]
];
const CONTRACTORS = ['Ruth Delaney', 'Femi Adeyemi', 'Kwame Asante', 'Clara Novak'];

const date = (y: number, m: number, d: number) => `${y}-${String(m).padStart(2, '0')}-${String(d).padStart(2, '0')}`;

export default function generate(): string {
	const rand = seededRandom(87202512);
	const employees: string[] = [];
	const completions: string[] = [];
	let nextId = 1;
	const add = (who: string, code: string) => {
		completions.push(`(${nextId++}, ${who}, '${code}', '${date(randInt(rand, 2015, 2025), randInt(rand, 1, 12), randInt(rand, 1, 28))}')`);
	};
	for (let e = 1; e <= 300; e++) {
		const hired = date(randInt(rand, 2015, 2025), randInt(rand, 1, 12), randInt(rand, 1, 28));
		let left = rand() < 0.12 ? `'${date(2025, randInt(rand, 1, 11), randInt(rand, 1, 28))}'` : 'NULL';
		// Nobody leaves before they were hired: clamp to the hire date (no extra rand() call).
		if (left !== 'NULL' && left < `'${hired}'`) left = `'${hired}'`;
		employees.push(`(${e}, '${pick(rand, FIRST)} ${pick(rand, LAST)}', '${hired}', ${left})`);
		const keen = rand();
		for (const [code, , mandatory] of COURSES) {
			const p = mandatory ? 0.55 + keen * 0.4 : 0.25;
			if (rand() < p) {
				add(`${e}, NULL`, code);
				if (rand() < 0.1) add(`${e}, NULL`, code);
			}
		}
	}
	for (let i = 0; i < 40; i++) {
		add(`NULL, '${pick(rand, CONTRACTORS)}'`, pick(rand, COURSES)[0]);
	}
	for (let i = completions.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[completions[i], completions[j]] = [completions[j], completions[i]];
	}
	return [
		`INSERT INTO employees VALUES\n${employees.join(',\n')};`,
		``,
		`INSERT INTO courses VALUES\n${COURSES.map(([c, t, m]) => `('${c}', '${t}', ${m})`).join(',\n')};`,
		``,
		`INSERT INTO training_completions VALUES\n${completions.join(',\n')};`,
		``
	].join('\n');
}

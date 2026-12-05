// Generated test: about 400 people across nine departments (two names repeat), from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger company';
export const checks = 'About 400 people in nine departments with leavers, unplaced hires and repeated department names: catches wrong averages, duplicated rows and wrong grain.';

const DEPARTMENTS = [
	[10, 'Engineering', 'Leeds', 78000],
	[20, 'Design', 'Leeds', 54000],
	[30, 'Finance', 'Bristol', 62000],
	[40, 'Engineering', 'Bristol', 71000],
	[50, 'Sales', 'Glasgow', 48000],
	[60, 'People', 'Remote', 45000],
	[70, 'Operations', 'Glasgow', 39000],
	[80, 'Design', 'Remote', 58000],
	[90, 'Sales', 'Leeds', 52000]
] as const;
const FIRST = ['Ada', 'Bram', 'Cleo', 'Dev', 'Esme', 'Farid', 'Greta', 'Hal', 'Ines', 'Jun', 'Kit', 'Lior', 'Mina', 'Nils', 'Orla', 'Pavel'] as const;
const LAST = ['Ashby', 'Brennan', 'Castell', 'Dunmore', 'Eklund', 'Fairley', 'Gorman', 'Hesketh', 'Iqbal', 'Jarvis', 'Kowal', 'Lund'] as const;

export default function generate(): string {
	// Seed chosen so no department average has exactly 0.005 as its last digits: there, ROUND(salary - avg, 2)
	// and salary - ROUND(avg, 2) would differ by 0.01, and the tests shouldn't hinge on that.
	const rand = seededRandom(20261224);
	const depts = DEPARTMENTS.map(([id, nm, office]) => `(${id}, '${nm}', '${office}')`);
	const rows: string[] = [];
	for (let id = 1; id <= 400; id++) {
		let dept = 'NULL';
		let base = 50000;
		if (rand() >= 0.02) {
			const d = pick(rand, DEPARTMENTS);
			dept = String(d[0]);
			base = d[3];
		}
		const salary = `${base + randInt(rand, -40, 120) * 250}.${pick(rand, ['00', '00', '00', '50'])}`;
		const left = rand() < 0.15 ? `'${2016 + randInt(rand, 0, 9)}-${String(randInt(rand, 1, 12)).padStart(2, '0')}-${String(randInt(rand, 1, 28)).padStart(2, '0')}'` : 'NULL';
		rows.push(`(${id}, '${pick(rand, FIRST)} ${pick(rand, LAST)}', ${dept}, ${salary}, ${left})`);
	}
	return `INSERT INTO departments VALUES\n${depts.join(',\n')};\nINSERT INTO employees VALUES\n${rows.join(',\n')};\n`;
}

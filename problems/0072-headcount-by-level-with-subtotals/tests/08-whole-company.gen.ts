// Generated test: about 420 employees across eight departments, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'The whole company';
export const checks = 'About 420 people across eight departments (two pairs share a name), with leavers spread through every department and a dozen unplaced new hires: catches leavers counted, wrong labels on the Unassigned block, extra CUBE rows and a wrong order at scale.';

const DEPARTMENTS: [number, string, string][] = [
	[10, 'Engineering', 'Leeds'],
	[20, 'Engineering', 'Bristol'],
	[30, 'Design', 'Bristol'],
	[40, 'Finance', 'Leeds'],
	[50, 'People', 'Glasgow'],
	[60, 'Sales', 'Remote'],
	[70, 'Sales', 'Glasgow'],
	[80, 'Operations', 'Leeds'],
];
const FIRST = ['Isla', 'Tomasz', 'Priya', 'Callum', 'Hana', 'Ruth', 'Marek', 'Lena', 'Freya', 'Owen', 'Simone', 'Dev', 'Amara', 'Jonah'];
const LAST = ['Brennan', 'Webb', 'Okafor', 'Reyes', 'Lindqvist', 'Adeyemi', 'Sowa', 'Holt', 'Castell', 'Varga', 'Mercer', 'Pike'];
// Weighted so the middle levels are the most common and directors are rare.
const LEVELS = ['L1', 'L1', 'L2', 'L2', 'L2', 'L3', 'L3', 'L3', 'L4', 'L4', 'L5', 'L6'];

const DAY = 86_400_000;
const day = (t: number) => new Date(t).toISOString().slice(0, 10);

export default function generate(): string {
	const rand = seededRandom(72101226);
	const depts = DEPARTMENTS.map(([id, n, o]) => `(${id}, '${n}', '${o}')`);
	const people: string[] = [];
	const start = Date.UTC(2015, 0, 5);
	for (let id = 1; id <= 420; id++) {
		const unplaced = rand() < 0.03;
		const dept = unplaced ? 'NULL' : String(pick(rand, DEPARTMENTS)[0]);
		const hired = unplaced ? Date.UTC(2025, 8, 1) + randInt(rand, 0, 60) * DAY : start + randInt(rand, 0, 3800) * DAY;
		const left = rand() < (unplaced ? 0.05 : 0.18);
		const leftOn = left ? `'${day(Math.min(hired + randInt(rand, 30, 600) * DAY, Date.UTC(2025, 10, 28)))}'` : 'NULL';
		people.push(`(${id}, '${pick(rand, FIRST)} ${pick(rand, LAST)}', ${dept}, '${pick(rand, LEVELS)}', '${day(hired)}', ${leftOn})`);
	}
	return `INSERT INTO departments VALUES\n${depts.join(',\n')};\nINSERT INTO employees VALUES\n${people.join(',\n')};\n`;
}

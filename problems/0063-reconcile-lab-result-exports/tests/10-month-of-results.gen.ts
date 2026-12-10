// Generated test: a month of results from both systems (about 1,000 lines each), from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A month of results';
export const checks = 'About 1,000 lines per export, with codes and units typed every way, repeat tests, no-unit and unanalysed results, and lines lost, doubled or mistyped in both directions: catches lost duplicates, NULL mismatches and missing cleaning at scale.';

interface Test {
	code: string;
	unit: string | null;
	min: number;
	max: number;
	scale: number;
}

const TESTS: Test[] = [
	{ code: 'HBA1C', unit: 'mmol/mol', min: 30, max: 90, scale: 1 },
	{ code: 'CHOL', unit: 'mmol/L', min: 30, max: 80, scale: 10 },
	{ code: 'GLU', unit: 'mmol/L', min: 40, max: 110, scale: 10 },
	{ code: 'FERR', unit: 'ug/L', min: 10, max: 300, scale: 1 },
	{ code: 'VITD', unit: 'nmol/L', min: 20, max: 120, scale: 1 },
	{ code: 'TSH', unit: 'mU/L', min: 3, max: 60, scale: 10 },
	{ code: 'B12', unit: 'ng/L', min: 150, max: 700, scale: 1 },
	{ code: 'INR', unit: null, min: 10, max: 40, scale: 10 }
];

/** Pads a string with a stray space at either end now and then. */
function pad(rand: () => number, s: string): string {
	let out = s;
	if (rand() < 0.15) out = ' ' + out;
	if (rand() < 0.15) out = out + ' ';
	return out;
}

function sqlText(s: string | null): string {
	return s === null ? 'NULL' : `'${s}'`;
}

function shuffle<T>(rand: () => number, items: T[]): T[] {
	for (let i = items.length - 1; i > 0; i--) {
		const j = Math.floor(rand() * (i + 1));
		const tmp = items[i];
		items[i] = items[j];
		items[j] = tmp;
	}
	return items;
}

export default function generate(): string {
	const rand = seededRandom(63122026);
	// Each line is [patient_id, code, taken_on, value, unit] before formatting.
	const lab: string[][] = [];
	const rec: string[][] = [];
	const addLab = (p: number, t: Test, day: string, value: string) => {
		lab.push([String(p), sqlText(t.code), `'${day}'`, value, sqlText(t.unit)]);
	};
	const addRec = (p: number, t: Test, day: string, value: string) => {
		const typedCode = pad(rand, rand() < 0.6 ? t.code.toLowerCase() : t.code);
		const typedUnit = t.unit === null ? null : pad(rand, rand() < 0.7 ? t.unit.toUpperCase() : t.unit);
		rec.push([String(p), sqlText(typedCode), `'${day}'`, value, sqlText(typedUnit)]);
	};
	for (let k = 0; k < 900; k++) {
		const p = randInt(rand, 1000, 1299);
		const t = pick(rand, TESTS);
		const day = `2025-03-${String(randInt(rand, 1, 31)).padStart(2, '0')}`;
		const raw = randInt(rand, t.min, t.max);
		const value = rand() < 0.04 ? 'NULL' : (raw / t.scale).toString();
		let copies = rand() < 0.08 ? randInt(rand, 2, 3) : 1;
		let recCopies = copies;
		const r = rand();
		if (r < 0.03) recCopies = copies - 1; // lost on the way to the record system
		else if (r < 0.05) recCopies = copies + 1; // sent twice to the record system
		else if (r < 0.07) {
			copies = 0; // only in the record system
		}
		for (let c = 0; c < copies; c++) addLab(p, t, day, value);
		if (r >= 0.07 && r < 0.09 && value !== 'NULL') {
			// mistyped value in the record system
			for (let c = 0; c < recCopies; c++) addRec(p, t, day, ((raw + 1) / t.scale).toString());
		} else {
			for (let c = 0; c < recCopies; c++) addRec(p, t, day, value);
		}
	}
	const fmt = (rows: string[][]) =>
		shuffle(rand, rows)
			.map((row, i) => `(${i + 1}, ${row.join(', ')})`)
			.join(',\n');
	return `INSERT INTO lab_export VALUES\n${fmt(lab)};\nINSERT INTO record_export VALUES\n${fmt(rec)};\n`;
}

// Generated test: three months of bookings at eight clinics (about 3,000 appointments), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three months of bookings';
export const checks = 'About 3,000 appointments from February to April 2025 at eight clinics, with every status, two withdrawn visit types still in use, a rarely booked type and a clinic that only opened in April: catches missing zeros, wrong filters and withdrawn types at scale (48 rows).';

const CLINICS = ['Harbourside', 'Eastgate', 'Millbrook', 'Riverside', 'Old Forge', 'Northfield', 'Quarry Lane', 'Westmoor'];
const TYPES: [string, string, boolean][] = [
	['gp_checkup', 'GP check-up', true],
	['physio_session', 'Physiotherapy', true],
	['dental_checkup', 'Dental check-up', true],
	['dental_hygiene', 'Dental hygiene', true],
	['nutrition_consult', 'Nutrition consultation', true],
	['child_review', 'Child health review', true],
	['posture_class', 'Posture class', false],
	['sports_massage', 'Sports massage', false]
];
const STATUSES = ['completed', 'completed', 'completed', 'completed', 'no_show', 'cancelled', 'cancelled'];
const QUARTER = 15 * 60_000;
const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(70122026);
	const clinics = CLINICS.map((name, i) => `(${i + 1}, '${name}', '${i % 2 ? 'Kestwick' : 'Brantley'}')`);
	const types = TYPES.map(([code, label, active]) => `('${code}', '${label}', ${active})`);
	const rows: string[] = [];
	const start = Date.UTC(2025, 1, 1); // 1 February 2025
	const today = Date.UTC(2025, 3, 10); // bookings after this are still scheduled
	for (let id = 5000; id < 8000; id++) {
		let clinic = randInt(rand, 1, 7);
		// The eighth clinic opened on 1 April: all its bookings are in April.
		const late = rand() < 0.03;
		if (late) clinic = 8;
		const day = late ? Date.UTC(2025, 3, 1) + randInt(rand, 0, 29) * DAY : start + randInt(rand, 0, 88) * DAY;
		const at = day + 7 * 3_600_000 + randInt(rand, 0, 55) * QUARTER; // 07:00 to 20:45
		// Child health reviews are rare and only at clinic 3; the rest are spread evenly.
		let type = pick(rand, TYPES)[0];
		if (type === 'child_review' && (clinic !== 3 || rand() < 0.7)) type = 'gp_checkup';
		const status = at >= today ? 'scheduled' : pick(rand, STATUSES);
		rows.push(`(${id}, ${1000 + randInt(rand, 0, 1500)}, ${clinic}, '${type}', '${status}', '${pgTimestamp(new Date(at))}')`);
	}
	return (
		`INSERT INTO clinics VALUES\n${clinics.join(',\n')};\n` +
		`INSERT INTO visit_types VALUES\n${types.join(',\n')};\n` +
		`INSERT INTO appointments VALUES\n${rows.join(',\n')};\n`
	);
}

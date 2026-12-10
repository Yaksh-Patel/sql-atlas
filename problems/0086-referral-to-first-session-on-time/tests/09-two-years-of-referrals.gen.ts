// Generated test: two years of physiotherapy referrals (about 600 referrals, 2,900 appointments), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two years of referrals';
export const checks =
	'About 600 referrals from 260 patients between January 2024 and November 2025, with missed and cancelled slots, repeat assessments, stray rows dated before their step, appointments late on the last day of a window and appointments booked without a referral: catches every rule at once and slow approaches (23 rows).';

const DAY = 86_400_000;
const START = Date.UTC(2024, 0, 1);
const LAST_REFERRAL = Date.UTC(2025, 10, 30);
const EXPORTED = Date.UTC(2025, 11, 15); // later slots are still 'scheduled'
const END = Date.UTC(2025, 11, 31);
const PATIENTS = 260;
const MISSED = ['no_show', 'cancelled'];

export default function generate(): string {
	const rand = seededRandom(86202512);
	const referrals: string[] = [];
	const appts: string[] = [];
	const slot = (day: number) => day + (7 * 4 + randInt(rand, 0, 55)) * 15 * 60_000; // 07:00 to 20:45
	const add = (patient: number, referral: number | null, type: string, at: number) => {
		if (at >= END) return;
		const status = at >= EXPORTED ? 'scheduled' : rand() < 0.16 ? pick(rand, MISSED) : 'completed';
		appts.push(`${patient}, ${referral ?? 'NULL'}, '${type}', '${status}', '${pgTimestamp(new Date(at))}'`);
	};
	let referralId = 40000;
	for (let day = START; day <= LAST_REFERRAL; day += DAY) {
		const today = rand() < 0.15 ? 0 : randInt(rand, 0, 2);
		for (let k = 0; k < today; k++) {
			const id = ++referralId;
			const patient = 1000 + randInt(rand, 1, PATIENTS);
			referrals.push(`(${id}, ${patient}, '${pgTimestamp(new Date(day)).slice(0, 10)}')`);
			if (rand() < 0.08) continue; // never seen
			// Assessments: mostly within the 14 days, some on the edge, some late, a few stray early rows.
			const assessments = rand() < 0.75 ? 1 : randInt(rand, 2, 3);
			let firstAssessDay = Infinity;
			for (let a = 0; a < assessments; a++) {
				const r = rand();
				const offset = r < 0.05 ? -randInt(rand, 1, 4) : r < 0.15 ? 14 : r < 0.22 ? 15 : r < 0.32 ? randInt(rand, 16, 26) : randInt(rand, 0, 13);
				const aDay = day + offset * DAY;
				if (offset >= 0) firstAssessDay = Math.min(firstAssessDay, aDay);
				add(patient, id, 'physio_assessment', slot(aDay));
			}
			if (firstAssessDay === Infinity) firstAssessDay = day + randInt(rand, 2, 10) * DAY;
			// Sessions, counted from the first assessment day: some the same day, some on day 28 or 29.
			const sessions = rand() < 0.12 ? 0 : randInt(rand, 1, 6);
			let sDay = firstAssessDay + (rand() < 0.08 ? -randInt(rand, 0, 2) : rand() < 0.1 ? 28 : rand() < 0.08 ? 29 : randInt(rand, 0, 40)) * DAY;
			for (let s = 0; s < sessions; s++) {
				add(patient, id, 'physio_session', slot(sDay));
				sDay += randInt(rand, 3, 14) * DAY;
			}
		}
	}
	// Appointments booked without a referral, for the same patients.
	for (let i = 0; i < 500; i++) {
		const at = slot(START + randInt(rand, 0, 720) * DAY);
		add(1000 + randInt(rand, 1, PATIENTS), null, pick(rand, ['gp_checkup', 'physio_session', 'physio_assessment', 'dental_checkup']), at);
	}
	// Shuffle, then number, so appointment ids say nothing about time.
	for (let i = appts.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[appts[i], appts[j]] = [appts[j], appts[i]];
	}
	const rows = appts.map((r, i) => `(${5000 + i}, ${r})`);
	return [
		`INSERT INTO referrals VALUES\n${referrals.join(',\n')};`,
		``,
		`INSERT INTO appointments VALUES\n${rows.join(',\n')};`,
		``
	].join('\n');
}

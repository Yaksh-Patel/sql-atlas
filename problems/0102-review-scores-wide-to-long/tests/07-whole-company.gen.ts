// Generated test: three years of quarterly reviews for 400 people (about 1,000 rows), from a fixed seed.
import { randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Whole company';
export const checks =
	'400 people over 2023 to 2025: joiners and leavers with empty quarters, long leave, rows left all NULL, and plenty of tied top scores within and across years. Catches every wrong pick and count at scale.';

export default function generate(): string {
	const rand = seededRandom(102202512);
	const rows: string[] = [];
	for (let e = 1; e <= 400; e++) {
		// Each person is here for a run of quarters somewhere in 2023 Q1 .. 2025 Q4 (0..11).
		const first = rand() < 0.4 ? 0 : randInt(rand, 0, 11);
		const last = rand() < 0.6 ? 11 : randInt(rand, first, 11);
		const level = randInt(rand, 2, 4); // a typical score for this person
		const leaveFrom = rand() < 0.1 ? randInt(rand, first, last) : -1;
		const leaveTo = leaveFrom < 0 ? -1 : leaveFrom + randInt(rand, 0, 3);
		for (let y = 0; y < 3; y++) {
			const yearFirst = y * 4;
			if (yearFirst + 3 < first || yearFirst > last) {
				// A row created in January but never filled in.
				if (yearFirst > last && yearFirst <= last + 4 && rand() < 0.3) rows.push(`(${e}, ${2023 + y}, NULL, NULL, NULL, NULL)`);
				continue;
			}
			const q: string[] = [];
			for (let k = 0; k < 4; k++) {
				const idx = yearFirst + k;
				if (idx < first || idx > last || (idx >= leaveFrom && idx <= leaveTo) || rand() < 0.04) q.push('NULL');
				else q.push(String(Math.min(5, Math.max(1, level + randInt(rand, -1, 1)))));
			}
			rows.push(`(${e}, ${2023 + y}, ${q.join(', ')})`);
		}
	}
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO review_scores VALUES\n${rows.join(',\n')};\n`;
}

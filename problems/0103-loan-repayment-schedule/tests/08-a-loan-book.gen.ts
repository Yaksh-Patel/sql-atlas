// Generated test: 40 loans with terms of 2 to 24 months (about 550 payments), from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A loan book';
export const checks =
	'40 loans at rates from 0% to 19.98%, issued on any day including month ends and 29 February, with instalments that leave last payments of every size. Catches drift from late rounding, wrong last payments and wrong due dates at scale.';

const DAYS = [1, 5, 12, 15, 20, 28, 29, 30, 31] as const;

export default function generate(): string {
	const rand = seededRandom(103202512);
	const rows: string[] = [];
	for (let i = 0; i < 40; i++) {
		const principal = randInt(rand, 50, 2000) * 10; // £500 to £20,000
		// Rates are multiples of 0.03, so balance × rate ÷ 1200 is an exact decimal.
		const rate = rand() < 0.1 ? 0 : randInt(rand, 1, 666) * 3; // hundredths of a percent
		const term = randInt(rand, 2, 24);
		// An instalment a bit above straight-line principal plus the first month's interest,
		// so the loan is paid off in at most `term` months.
		const pence = Math.ceil((principal * 100) / term + (principal * rate) / 1200 + randInt(rand, 0, 900));
		const year = randInt(rand, 2023, 2025);
		const month = randInt(rand, 1, 12);
		const lastDay = new Date(Date.UTC(year, month, 0)).getUTCDate();
		const day = Math.min(pick(rand, DAYS), lastDay);
		const issued = `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
		const r = (rate / 100).toFixed(2);
		rows.push(`(${401 + i}, ${principal.toFixed(2)}, ${r}, ${(pence / 100).toFixed(2)}, '${issued}')`);
	}
	rows.push(`(441, 1000.00, 0.00, 100.00, '2024-02-29')`);
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO loans VALUES\n${rows.join(',\n')};\n`;
}

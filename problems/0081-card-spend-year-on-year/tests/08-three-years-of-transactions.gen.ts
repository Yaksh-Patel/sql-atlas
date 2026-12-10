// Generated test: three years of transactions (2023 to 2025, about 3,000 rows), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three years of transactions';
export const checks =
	'About 3,000 rows from January 2023 to December 2025, with a few months that have no card purchases at all (some in 2024, one in 2025), refunds, transfers, salaries, unmatched payments and purchases on the edges of months: catches rows counted instead of months, a reach back to 2023, and the year-end boundaries at scale.';

const CATEGORIES: [string, number, number][] = [
	['groceries', 500, 15000],
	['dining', 300, 6000],
	['travel', 3000, 90000],
	['fuel', 2000, 9000],
	['entertainment', 500, 4000],
	['online_retail', 400, 25000],
	['health', 300, 5000]
];

// Months (year, 0-based month) with no card purchases at all; other payments still happen.
const QUIET = new Set(['2023-7', '2024-2', '2024-4', '2024-10', '2025-5']);

export default function generate(): string {
	const rand = seededRandom(81122026);
	const rows: string[] = [];
	let id = 71001;
	const money = (lo: number, hi: number) => (randInt(rand, lo, hi) / 100).toFixed(2);
	for (let y = 2023; y <= 2025; y++) {
		for (let mo = 0; mo < 12; mo++) {
			const start = Date.UTC(y, mo, 1);
			const end = Date.UTC(y, mo + 1, 1);
			const at = () => {
				// one row in eight sits in the first or last second of the month
				const r = rand();
				if (r < 0.06) return pgTimestamp(new Date(start));
				if (r < 0.12) return pgTimestamp(new Date(end - 1000));
				return pgTimestamp(new Date(start + Math.floor(rand() * ((end - start) / 1000)) * 1000));
			};
			const quiet = QUIET.has(`${y}-${mo}`);
			const n = randInt(rand, 50, 110);
			for (let i = 0; i < n; i++) {
				const account = randInt(rand, 5001, 5150);
				const roll = rand();
				if (roll < 0.75 && !quiet) {
					const [cat, lo, hi] = pick(rand, CATEGORIES);
					rows.push(`(${id++}, ${account}, 'debit', ${money(lo, hi)}, '${at()}', '${cat}', 'Card purchase')`);
				} else if (roll < 0.82) {
					const [cat, lo, hi] = pick(rand, CATEGORIES);
					rows.push(`(${id++}, ${account}, 'credit', ${money(lo, hi)}, '${at()}', '${cat}', 'Card refund')`);
				} else if (roll < 0.92) {
					rows.push(`(${id++}, ${account}, 'debit', ${money(5000, 150000)}, '${at()}', NULL, 'Transfer out')`);
				} else if (roll < 0.98) {
					rows.push(`(${id++}, ${account}, 'credit', ${money(150000, 450000)}, '${at()}', NULL, 'Salary')`);
				} else {
					rows.push(`(${id++}, NULL, 'credit', ${money(1000, 50000)}, '${at()}', NULL, 'Unmatched reference')`);
				}
			}
		}
	}
	// Shuffle so ids and the physical row order say nothing about time.
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO transactions VALUES\n${rows.join(',\n')};\n`;
}

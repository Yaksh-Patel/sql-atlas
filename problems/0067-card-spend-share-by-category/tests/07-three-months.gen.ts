// Generated test: three months of transactions on 120 accounts (about 2,400 rows), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three months of transactions';
export const checks =
	'About 2,400 rows from September to November 2025 in seven categories, with refunds, transfers, salaries and unmatched payments mixed in: catches the wrong total, refunds counted or netted, and month edges at scale.';

const CATEGORIES: [string, number, number][] = [
	['groceries', 500, 15000],
	['dining', 300, 6000],
	['travel', 3000, 90000],
	['fuel', 2000, 9000],
	['entertainment', 500, 4000],
	['online_retail', 400, 25000],
	['health', 300, 5000]
];

export default function generate(): string {
	const rand = seededRandom(67122026);
	const start = Date.UTC(2025, 8, 1);
	const span = Date.UTC(2025, 11, 1) - start;
	const rows: string[] = [];
	let id = 71001;
	const at = () => {
		// a fifth of the rows land within a day of a month boundary
		if (rand() < 0.2) {
			const edge = pick(rand, [Date.UTC(2025, 9, 1), Date.UTC(2025, 10, 1)]);
			return pgTimestamp(new Date(edge + randInt(rand, -86_400, 86_399) * 1000));
		}
		return pgTimestamp(new Date(start + Math.floor(rand() * (span / 1000)) * 1000));
	};
	const money = (lo: number, hi: number) => (randInt(rand, lo, hi) / 100).toFixed(2);
	while (rows.length < 2400) {
		const account = randInt(rand, 5001, 5120);
		const roll = rand();
		if (roll < 0.8) {
			const [cat, lo, hi] = pick(rand, CATEGORIES);
			rows.push(`(${id++}, ${account}, 'debit', ${money(lo, hi)}, '${at()}', '${cat}', 'Card purchase')`);
			if (rand() < 0.08) {
				rows.push(`(${id++}, ${account}, 'credit', ${money(lo, hi)}, '${at()}', '${cat}', 'Card refund')`);
			}
		} else if (roll < 0.9) {
			rows.push(`(${id++}, ${account}, 'debit', ${money(5000, 150000)}, '${at()}', NULL, 'Transfer out')`);
		} else if (roll < 0.97) {
			rows.push(`(${id++}, ${account}, 'credit', ${money(150000, 450000)}, '${at()}', NULL, 'Salary')`);
		} else {
			rows.push(`(${id++}, NULL, 'credit', ${money(1000, 50000)}, '${at()}', NULL, 'Unmatched reference')`);
		}
	}
	return `INSERT INTO transactions VALUES\n${rows.join(',\n')};\n`;
}

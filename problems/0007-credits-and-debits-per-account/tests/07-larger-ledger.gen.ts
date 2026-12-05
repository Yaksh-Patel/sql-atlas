// Generated test: a year of transactions on 60 accounts (about 2,500 rows), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger ledger';
export const checks = 'A year of transactions on 60 accounts, some one-sided and a few unmatched: catches wrong grain and NULL totals at scale.';

const CREDITS = ['Salary', 'Transfer in', 'Refund', 'Interest', 'Cashback'] as const;
const DEBITS = ['Groceries', 'Rent', 'Fuel', 'Restaurant', 'Utilities', 'Online purchase'] as const;

export default function generate(): string {
	const rand = seededRandom(70072026);
	const start = Date.UTC(2024, 0, 1);
	const rows: string[] = [];
	let id = 70001;
	for (let account = 5001; account <= 5060; account++) {
		// Every tenth account only receives money; every seventh only spends it.
		const onlyCredits = account % 10 === 0;
		const onlyDebits = !onlyCredits && account % 7 === 0;
		for (let k = randInt(rand, 1, 80); k > 0; k--) {
			const credit = onlyCredits || (!onlyDebits && rand() < 0.4);
			const cents = credit ? randInt(rand, 100, 400_000) : randInt(rand, 100, 60_000);
			const t = new Date(start + randInt(rand, 0, 365 * 86_400 - 1) * 1000);
			const what = credit ? pick(rand, CREDITS) : pick(rand, DEBITS);
			rows.push(`(${id++}, ${account}, '${credit ? 'credit' : 'debit'}', ${(cents / 100).toFixed(2)}, '${pgTimestamp(t)}', '${what}')`);
		}
	}
	for (let k = 0; k < 12; k++) {
		const t = new Date(start + randInt(rand, 0, 365 * 86_400 - 1) * 1000);
		rows.push(`(${id++}, NULL, 'credit', ${(randInt(rand, 100, 50_000) / 100).toFixed(2)}, '${pgTimestamp(t)}', 'Unrecognised reference')`);
	}
	return `INSERT INTO transactions VALUES\n${rows.join(',\n')};\n`;
}

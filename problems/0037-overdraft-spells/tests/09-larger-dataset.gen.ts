// Generated test: a quarter of postings for 40 accounts (about 2,400 transactions), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Three months of postings for 40 accounts, with midnight batches that share a timestamp, backdated late postings and unmatched payments: catches wrong grain, wrong ordering and slow approaches.';

const DEBITS = ['Card payment', 'Groceries', 'Rent', 'Fuel', 'Direct debit', 'Transfer out', 'Overdraft fee'] as const;
const CREDITS = ['Salary', 'Transfer in', 'Refund'] as const;

interface Txn {
	account: number | null;
	credit: boolean;
	cents: number;
	at: number; // ms since epoch
	desc: string;
}

export default function generate(): string {
	const rand = seededRandom(20261237);
	const start = Date.UTC(2025, 0, 1);
	const accounts: string[] = [];
	const txns: Txn[] = [];
	for (let account = 5001; account <= 5040; account++) {
		accounts.push(`(${account}, ${(randInt(rand, 0, 150_000) / 100).toFixed(2)})`);
		for (let k = randInt(rand, 30, 90); k > 0; k--) {
			const day = randInt(rand, 0, 89);
			// About one posting in five lands in the midnight batch, so same-timestamp rows are common.
			const second = rand() < 0.2 ? 0 : randInt(rand, 1, 86_399);
			const credit = rand() < 0.3;
			txns.push({
				account,
				credit,
				cents: credit ? randInt(rand, 2_000, 90_000) : randInt(rand, 100, 45_000),
				at: start + day * 86_400_000 + second * 1000,
				desc: credit ? pick(rand, CREDITS) : pick(rand, DEBITS),
			});
		}
	}
	for (let k = 0; k < 40; k++) {
		txns.push({
			account: null,
			credit: true,
			cents: randInt(rand, 100, 200_000),
			at: start + randInt(rand, 0, 89 * 86_400 + 86_399) * 1000,
			desc: 'Unrecognised reference',
		});
	}
	// Ids follow posting order, except that a few late postings are backdated by up to five days.
	txns.sort((a, b) => a.at - b.at);
	const rows = txns.map((t, i) => {
		const at = rand() < 0.03 ? t.at - randInt(rand, 1, 5) * 86_400_000 : t.at;
		const amount = (t.cents / 100).toFixed(2);
		return `(${70001 + i}, ${t.account ?? 'NULL'}, '${t.credit ? 'credit' : 'debit'}', ${amount}, '${pgTimestamp(new Date(at))}', '${t.desc}')`;
	});
	return `INSERT INTO accounts VALUES\n${accounts.join(',\n')};\n\nINSERT INTO transactions VALUES\n${rows.join(',\n')};\n`;
}

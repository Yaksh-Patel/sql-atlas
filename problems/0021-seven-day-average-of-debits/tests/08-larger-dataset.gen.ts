// Generated test: about three months of bank-wide transactions (roughly 1,500 rows), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Mid-January to mid-April with busy days, quiet days and credits mixed in: catches wrong grain, joins that multiply rows, and frames of the wrong size.';

const DEBITS = ['Groceries', 'Rent', 'Fuel', 'Online purchase', 'Utility bill', 'Restaurant', 'Transfer out'] as const;
const CREDITS = ['Salary', 'Transfer in', 'Refund', 'Unrecognised reference'] as const;

export default function generate(): string {
	const rand = seededRandom(20261206);
	const start = Date.UTC(2025, 0, 15);
	const rows: string[] = [];
	let id = 70001;
	for (let day = 0; day < 90; day++) {
		if (rand() < 0.2) continue; // a quiet day
		for (let k = randInt(rand, 1, 30); k > 0; k--) {
			const t = new Date(start + day * 86_400_000 + randInt(rand, 0, 86_399) * 1000);
			const credit = rand() < 0.3;
			const desc = credit ? pick(rand, CREDITS) : pick(rand, DEBITS);
			const account = desc === 'Unrecognised reference' ? 'NULL' : String(randInt(rand, 5001, 5060));
			const amount = (randInt(rand, 100, credit ? 300_000 : 150_000) / 100).toFixed(2);
			rows.push(`(${id++}, ${account}, '${credit ? 'credit' : 'debit'}', ${amount}, '${pgTimestamp(t)}', '${desc}')`);
		}
	}
	return `INSERT INTO transactions VALUES\n${rows.join(',\n')};\n`;
}

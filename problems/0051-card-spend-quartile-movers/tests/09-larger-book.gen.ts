// Generated test: a year of card spending by 150 customers (about 1,600 transactions), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger book of customers';
export const checks =
	'A year of spending by 150 customers, many with equal totals, some with two cards, some spending in one half only, plus repayments, current accounts and purchases outside 2025: catches tie-breaking and wrong quartile sizes at scale.';

const PURCHASES = ['Groceries', 'Restaurant', 'Flights', 'Hotel', 'Clothes', 'Online purchase', 'Fuel'] as const;

export default function generate(): string {
	const rand = seededRandom(51052025);
	const accounts: string[] = [];
	const txns: string[] = [];
	let accountId = 5001;
	let txnId = 70001;
	const H1 = Date.UTC(2025, 0, 1);
	const H2 = Date.UTC(2025, 6, 1);
	const END = Date.UTC(2026, 0, 1);
	const at = (from: number, to: number) => new Date(from + randInt(rand, 0, (to - from) / 1000 - 1) * 1000);
	// Amounts come from a short list of round figures, so many customers end up with equal totals.
	const amount = () => (randInt(rand, 1, 12) * 25).toFixed(2);
	const add = (account: number | null, dir: string, amt: string, t: Date, what: string) =>
		txns.push(`(${txnId++}, ${account ?? 'NULL'}, '${dir}', ${amt}, '${pgTimestamp(t)}', '${what}')`);

	for (let customer = 1; customer <= 150; customer++) {
		const cards = [accountId++];
		accounts.push(`(${cards[0]}, ${customer}, 'credit_card')`);
		if (customer % 6 === 0) {
			cards.push(accountId++);
			accounts.push(`(${cards[1]}, ${customer}, 'credit_card')`);
		}
		const current = accountId++;
		accounts.push(`(${current}, ${customer}, 'current')`);

		// Every ninth customer spends in the first half only, every eleventh in the second only.
		const inH1 = customer % 11 !== 0;
		const inH2 = customer % 9 !== 0;
		for (const [from, to, on] of [
			[H1, H2, inH1],
			[H2, END, inH2]
		] as const) {
			if (!on) continue;
			for (let k = randInt(rand, 1, 6); k > 0; k--) add(pick(rand, cards), 'debit', amount(), at(from, to), pick(rand, PURCHASES));
		}
		// Noise that is not card spend in 2025.
		add(cards[0], 'credit', randInt(rand, 100, 3000).toFixed(2), at(H1, END), 'Card repayment');
		add(current, 'debit', randInt(rand, 50, 2500).toFixed(2), at(H1, END), 'Rent');
		if (rand() < 0.3) add(cards[0], 'debit', amount(), at(Date.UTC(2024, 6, 1), H1), 'Online purchase');
		if (rand() < 0.3) add(cards[0], 'debit', amount(), at(Date.UTC(2024, 0, 1), Date.UTC(2024, 2, 1)), 'Online purchase');
		if (rand() < 0.2) add(cards[0], 'debit', amount(), new Date(H2 - 1000), 'Late-night purchase');
		if (rand() < 0.2) add(cards[0], 'debit', amount(), new Date(END - 1000), 'New Year purchase');
	}
	for (let k = 0; k < 10; k++) add(null, 'credit', amount(), at(H1, END), 'Unrecognised reference');

	return `INSERT INTO accounts VALUES\n${accounts.join(',\n')};\n\nINSERT INTO transactions VALUES\n${txns.join(',\n')};\n`;
}

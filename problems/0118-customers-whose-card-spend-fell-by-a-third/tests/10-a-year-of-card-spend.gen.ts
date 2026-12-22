// Generated test: about 250 customers and 5,000 transactions over a year, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A year of card spend';
export const checks =
	'About 250 customers and 5,000 transactions from October 2024 to 18 September 2025: steady, falling, stopped and new customers, some with two accounts, with refunds, rent and salaries mixed in and rows loaded out of order.';

const FIRST = ['Amara', 'Jonah', 'Petra', 'Luis', 'Ingrid', 'Femi', 'Ruby', 'Noor', 'Stefan', 'Mina', 'Caleb', 'Yara'];
const LAST = ['Osei', 'Whitlock', 'Vasik', 'Carrasco', 'Solheim', 'Balogun', 'Castellan', 'Haddad', 'Brandt', 'Kowal'];
const CATEGORIES = ['groceries', 'dining', 'travel', 'fuel', 'entertainment', 'online_retail', 'health'];

export default function generate(): string {
	const rand = seededRandom(118_2025);
	const customers: string[] = [];
	const accounts: string[] = [];
	const txns: string[] = [];
	const add = (account: number | null, direction: string, cents: number, at: Date, category: string | null) =>
		txns.push(`${account ?? 'NULL'}, '${direction}', ${(cents / 100).toFixed(2)}, '${pgTimestamp(at)}', ${category ? `'${category}'` : 'NULL'}`);
	for (let c = 1; c <= 250; c++) {
		customers.push(`(${c}, '${pick(rand, FIRST)} ${pick(rand, LAST)}')`);
		const own = [5000 + c];
		accounts.push(`(${5000 + c}, ${c}, '${pick(rand, ['credit_card', 'credit_card', 'current'])}')`);
		if (rand() < 0.3) {
			own.push(5500 + c);
			accounts.push(`(${5500 + c}, ${c}, 'credit_card')`);
		}
		const kind = pick(rand, ['steady', 'steady', 'falling', 'falling', 'stopped', 'new', 'patchy']);
		const usual = randInt(rand, 2000, 30000);
		// Month 0 is October 2024, month 11 is September 2025 (unfinished); recent is 8 to 10, earlier 5 to 7.
		for (let m = 0; m < 12; m++) {
			if (kind === 'stopped' && m >= 8) continue;
			if (kind === 'new' && m < 8) continue;
			if (kind === 'patchy' && rand() < 0.5) continue;
			const level = kind === 'falling' && m >= 8 ? 0.3 + rand() * 0.6 : 0.8 + rand() * 0.4;
			const days = m === 11 ? 17 : new Date(Date.UTC(2024, 10 + m, 0)).getUTCDate();
			const when = () => new Date(Date.UTC(2024, 9 + m, randInt(rand, 1, days), randInt(rand, 0, 23), randInt(rand, 0, 59)));
			for (let k = randInt(rand, 1, 2); k > 0; k--) {
				add(pick(rand, own), 'debit', Math.round(usual * level) + randInt(rand, 0, 99), when(), pick(rand, CATEGORIES));
			}
			if (rand() < 0.1) add(pick(rand, own), 'credit', randInt(rand, 500, usual), when(), pick(rand, CATEGORIES));
			if (rand() < 0.2) add(own[0], 'debit', randInt(rand, 40000, 120000), when(), null);
			if (rand() < 0.15) add(own[0], 'credit', randInt(rand, 150000, 300000), when(), null);
		}
	}
	add(null, 'credit', 15000, new Date(Date.UTC(2025, 8, 18, 11, 12)), null);
	for (let i = txns.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[txns[i], txns[j]] = [txns[j], txns[i]];
	}
	const rows = txns.map((t, i) => `(${70001 + i}, ${t})`);
	return [
		`INSERT INTO customers VALUES\n${customers.join(',\n')};`,
		`INSERT INTO accounts VALUES\n${accounts.join(',\n')};`,
		`INSERT INTO transactions VALUES\n${rows.join(',\n')};\n`
	].join('\n\n');
}

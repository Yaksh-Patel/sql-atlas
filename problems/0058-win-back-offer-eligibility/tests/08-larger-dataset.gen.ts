// Generated test: 2,000 customers with every kind of disqualifier and a suppression list with NULL rows, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'2,000 customers with last orders, consent, unsubscribes, countries and VIP flags spread across every case, and 150 suppression rows including two with no customer: catches each filtering slip at scale.';

const COUNTRIES = ['GB', 'GB', 'GB', 'GB', 'IE', 'IE', 'NL', 'DE', 'FR', 'BE', 'US'];
const DOMAINS = ['leafmail.example', 'post.example', 'inbox.example', 'greenhouse.example'];
const REASONS = ['complaint', 'bounced', 'legal_request'];
const DAY = 86_400_000;
const SQL_NULL = 'NULL';

const ts = (ms: number) => `'${pgTimestamp(new Date(ms))}'`;

export default function generate(): string {
	const rand = seededRandom(58202612);
	const report = Date.UTC(2026, 6, 1); // 2026-07-01 00:00:00
	const windowStart = Date.UTC(2026, 0, 2); // 2026-01-02 00:00:00
	const windowEnd = Date.UTC(2026, 3, 3); // 2026-04-03 00:00:00
	const customers: string[] = [];
	for (let id = 5000; id < 7000; id++) {
		let lastOrder: string;
		const o = rand();
		if (o < 0.05) lastOrder = SQL_NULL;
		else if (o < 0.08) lastOrder = ts(pick(rand, [windowStart, windowEnd, windowEnd - DAY, windowStart - 1000]));
		else if (o < 0.1) lastOrder = ts(windowEnd - DAY + randInt(rand, 1, 86_399) * 1000); // later on 2 April
		else lastOrder = ts(report - randInt(rand, 1, 365 * 86_400) * 1000);
		const c = rand();
		const optIn = c < 0.7 ? 'true' : c < 0.85 ? 'false' : SQL_NULL;
		let unsub: string;
		const u = rand();
		if (u < 0.78) unsub = SQL_NULL;
		else if (u < 0.92) unsub = ts(report - randInt(rand, 1, 300 * 86_400) * 1000);
		else if (u < 0.94) unsub = ts(report);
		else unsub = ts(report + randInt(rand, 0, 6 * 86_400) * 1000);
		const vip = rand() < 0.1 ? 'true' : 'false';
		const email = `customer${id}@${pick(rand, DOMAINS)}`;
		customers.push(`(${id}, '${email}', '${pick(rand, COUNTRIES)}', ${vip}, ${optIn}, ${unsub}, ${lastOrder})`);
	}
	// Shuffle so the table isn't stored in customer_id order.
	for (let i = customers.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		const t = customers[i];
		customers[i] = customers[j];
		customers[j] = t;
	}
	const suppressions: string[] = [];
	for (let id = 1; id <= 150; id++) {
		const customer = id === 40 || id === 111 ? SQL_NULL : String(randInt(rand, 5000, 6999));
		const added = ts(report - randInt(rand, 1, 400 * 86_400) * 1000);
		suppressions.push(`(${id}, ${customer}, '${pick(rand, REASONS)}', ${added})`);
	}
	return `INSERT INTO customers VALUES\n${customers.join(',\n')};\nINSERT INTO suppression_list VALUES\n${suppressions.join(',\n')};\n`;
}

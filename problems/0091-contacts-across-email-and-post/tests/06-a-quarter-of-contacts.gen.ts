// Generated test: emails and letters for 300 customers from May to November 2025 (about 2,800 rows), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A busy quarter';
export const checks =
	'About 1,800 emails and 1,000 letters for 300 customers from May to November 2025, with monthly statement runs that put an email and a letter on the same day, letters posted in batches, bounces, single-channel customers and contacts on the edges of the quarter: catches dropped repeats, lost customers and the boundaries at scale.';

const TEMPLATES = ['statement_ready', 'payment_reminder', 'rate_change', 'card_expiry'];
const LETTERS = ['statement', 'arrears_notice', 'rate_change', 'card_expiry', 'annual_summary'];
const DAY = 86_400_000;
const START = Date.UTC(2025, 4, 1); // 1 May 2025
const END = Date.UTC(2025, 11, 1); // 1 December 2025

export default function generate(): string {
	const rand = seededRandom(91122026);
	const emails: string[] = [];
	const letters: string[] = [];
	let emailId = 420001;
	let letterId = 660001;
	const days = (END - START) / DAY;
	// Days the quarter turns on, plus the monthly statement days (the 2nd).
	const hotDays = [
		Date.UTC(2025, 5, 30), Date.UTC(2025, 6, 1), Date.UTC(2025, 8, 30), Date.UTC(2025, 9, 1),
		Date.UTC(2025, 6, 2), Date.UTC(2025, 7, 2), Date.UTC(2025, 8, 2)
	];
	const someDay = () => (rand() < 0.3 ? pick(rand, hotDays) : START + randInt(rand, 0, days - 1) * DAY);
	const isoDate = (ms: number) => new Date(ms).toISOString().slice(0, 10);
	for (let c = 1; c <= 300; c++) {
		const mode = rand(); // a quarter email only, a fifth post only, the rest both
		const useEmail = mode >= 0.2;
		const usePost = mode < 0.2 || mode >= 0.45;
		if (useEmail) {
			const n = randInt(rand, 1, 12);
			for (let i = 0; i < n; i++) {
				const day = someDay();
				const r = rand();
				const second = r < 0.08 ? 0 : r < 0.16 ? 86_399 : randInt(rand, 0, 86_399);
				const bounced = rand() < 0.08;
				emails.push(`(${emailId++}, ${c}, '${pgTimestamp(new Date(day + second * 1000))}', '${pick(rand, TEMPLATES)}', ${bounced})`);
				// a follow-up the same day
				if (rand() < 0.1) {
					const later = Math.min(86_399, second + randInt(rand, 60, 7200));
					emails.push(`(${emailId++}, ${c}, '${pgTimestamp(new Date(day + later * 1000))}', 'payment_reminder', false)`);
				}
				// a letter the same day
				if (usePost && rand() < 0.25) letters.push(`(${letterId++}, ${c}, '${isoDate(day)}', '${pick(rand, LETTERS)}')`);
			}
		}
		if (usePost) {
			const n = randInt(rand, 1, 5);
			for (let i = 0; i < n; i++) {
				const day = someDay();
				const batch = rand() < 0.2 ? 2 : 1; // two letters posted together
				for (let b = 0; b < batch; b++) letters.push(`(${letterId++}, ${c}, '${isoDate(day)}', '${pick(rand, LETTERS)}')`);
			}
		}
	}
	const shuffle = (rows: string[]) => {
		for (let i = rows.length - 1; i > 0; i--) {
			const j = randInt(rand, 0, i);
			[rows[i], rows[j]] = [rows[j], rows[i]];
		}
	};
	shuffle(emails);
	shuffle(letters);
	return [`INSERT INTO customer_emails VALUES\n${emails.join(',\n')};`, ``, `INSERT INTO letters VALUES\n${letters.join(',\n')};`, ``].join('\n');
}

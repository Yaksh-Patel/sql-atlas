// Generated test: two years of orders (about 1,500), including two months with no delivered orders, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two years of orders';
export const checks = 'Two full years of orders with two quiet months: catches a running total that does not restart each January, a skipped month, and wrong grain.';

const STATUSES = ['delivered', 'delivered', 'delivered', 'delivered', 'shipped', 'pending', 'cancelled', 'returned'] as const;

export default function generate(): string {
	const rand = seededRandom(20261206);
	const rows: string[] = [];
	let id = 1000;
	for (let m = 0; m < 24; m++) {
		const year = 2023 + Math.floor((m + 5) / 12);
		const month = (m + 5) % 12; // June 2023 to May 2025
		const days = new Date(Date.UTC(year, month + 1, 0)).getUTCDate();
		const quiet = m === 8 || m === 15; // February 2024 and September 2024: nothing delivered
		for (let k = randInt(rand, 40, 85); k > 0; k--) {
			const status = quiet ? pick(rand, ['pending', 'cancelled', 'shipped'] as const) : pick(rand, STATUSES);
			const cents = randInt(rand, 250, 90000);
			const t = new Date(Date.UTC(year, month, randInt(rand, 1, days)) + randInt(rand, 0, 86_399) * 1000);
			rows.push(`(${id++}, '${status}', ${(cents / 100).toFixed(2)}, '${pgTimestamp(t)}')`);
		}
	}
	return `INSERT INTO orders VALUES\n${rows.join(',\n')};\n`;
}

// Generated test: 250 customers and about 2,000 orders from 2023 to 2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three years of orders';
export const checks = 'About 2,000 orders from 250 customers between 2023 and 2025, in every status, with some delivered orders sharing a moment and rows stored in shuffled order: catches the default frame, a missing partition, missing tie-breakers, filters in the wrong place and joins that fan out, at scale.';

const STATUSES = ['delivered', 'delivered', 'delivered', 'delivered', 'shipped', 'pending', 'returned', 'cancelled'] as const;
const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(73122026);
	const start = Date.UTC(2023, 0, 1);
	const end = Date.UTC(2025, 11, 31);
	const rows: string[] = [];
	let id = 1000;
	for (let customer = 1; customer <= 250; customer++) {
		let t = start + randInt(rand, 0, 900) * DAY + randInt(rand, 0, 86_399) * 1000;
		for (let k = randInt(rand, 1, 14); k > 0 && t < end; k--) {
			const cents = randInt(rand, 250, 45_000);
			const amount = (cents / 100).toFixed(2);
			rows.push(`(${id++}, ${customer}, '${pick(rand, STATUSES)}', ${amount}, '${pgTimestamp(new Date(t))}')`);
			// About one order in eight is a second delivered order placed at the same moment.
			if (rand() < 0.12) {
				const twin = (randInt(rand, 250, 45_000) / 100).toFixed(2);
				rows.push(`(${id++}, ${customer}, 'delivered', ${twin}, '${pgTimestamp(new Date(t))}')`);
			}
			t += randInt(rand, 1, 120) * DAY + randInt(rand, -43_200, 43_200) * 1000;
		}
	}
	// Shuffle, so the stored order says nothing about time or order_id.
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO orders VALUES\n${rows.join(',\n')};\n`;
}

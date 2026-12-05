// Generated test: 300 customers with 0 to 6 orders each (about 900 orders), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'A year of orders from 300 customers, some cancelled: catches LAG across customers, quick later orders, and wrong grain.';

const STATUSES = ['delivered', 'delivered', 'delivered', 'shipped', 'pending', 'returned', 'cancelled'] as const;

export default function generate(): string {
	const rand = seededRandom(20261207);
	const start = Date.UTC(2024, 0, 1);
	const rows: string[] = [];
	let id = 1000;
	for (let customer = 1; customer <= 300; customer++) {
		let t = start + randInt(rand, 0, 300) * 86_400_000 + randInt(rand, 0, 86_399) * 1000;
		for (let k = randInt(rand, 0, 6); k > 0; k--) {
			rows.push(`(${id++}, ${customer}, '${pick(rand, STATUSES)}', '${pgTimestamp(new Date(t))}')`);
			t += randInt(rand, 0, 45) * 86_400_000 + randInt(rand, -43_200, 43_200) * 1000;
		}
	}
	return `INSERT INTO orders VALUES\n${rows.join(',\n')};\n`;
}

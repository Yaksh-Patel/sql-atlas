// Generated test: three years of orders from 500 customers (about 2,500 orders), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three years of orders';
export const checks =
	'About 2,500 orders from 500 customers between 2023 and 2025, in shuffled order, with repeat orders in the same month, first orders on both sides of New Year 2025 and orders late on month ends: catches first orders taken from 2025 only, counting orders instead of buyers and the wrong grain at scale (12 rows).';

const CUSTOMERS = 500;
const START = Date.UTC(2023, 0, 1);
const END = Date.UTC(2026, 0, 1);
const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(83202512);
	const rows: string[] = [];
	for (let c = 1; c <= CUSTOMERS; c++) {
		// First orders spread over all three years, so about a third of the buyers start in 2025.
		let at = START + Math.floor(rand() * (END - START - DAY));
		const orders = randInt(rand, 1, 11);
		for (let k = 0; k < orders && at < END; k++) {
			const cents = randInt(rand, 250, 90_000);
			rows.push(`${c}, ${(cents / 100).toFixed(2)}, '${pgTimestamp(new Date(at))}'`);
			// Sometimes a quick repeat in the same few days, sometimes weeks or months later.
			const gapDays = rand() < 0.35 ? randInt(rand, 0, 4) : randInt(rand, 10, 160);
			at += gapDays * DAY + randInt(rand, 0, 86_399) * 1000;
			if (rand() < 0.03) at = Math.floor(at / DAY) * DAY + DAY - 1000; // 23:59:59
		}
	}
	// Shuffle, then number, so order ids say nothing about time.
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	const values = rows.map((r, i) => `(${10_000 + i}, ${r})`);
	return `INSERT INTO orders VALUES\n${values.join(',\n')};\n`;
}

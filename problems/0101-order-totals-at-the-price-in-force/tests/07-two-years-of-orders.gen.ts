// Generated test: 80 products with two years of price changes and 900 orders priced against them, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two years of orders';
export const checks =
	'80 products with 1 to 6 price periods each over 2024 and 2025 (changes at any minute of the day, sales that go back up, gaps off sale, withdrawn products) and 900 orders of 1 to 4 lines, about one in twelve placed exactly at a change: catches every wrong period test at scale and slow joins.';

const MIN = 60_000;
const DAY = 86_400_000;
const START = Date.UTC(2024, 0, 1);
const END = Date.UTC(2025, 11, 31);

type Period = { from: number; to: number | null; price: number };

export default function generate(): string {
	const rand = seededRandom(101_2025);
	const history: string[] = [];
	const periods = new Map<number, Period[]>();
	const changes: number[] = [];

	for (let product = 100; product < 180; product++) {
		const list: Period[] = [];
		let from = START + randInt(rand, 0, 200) * DAY + randInt(rand, 0, 1439) * MIN;
		let pence = randInt(rand, 250, 12000);
		const count = randInt(rand, 1, 6);
		for (let k = 0; k < count; k++) {
			const last = k === count - 1;
			const withdrawn = last && rand() < 0.15;
			let to: number | null = last && !withdrawn ? null : from + randInt(rand, 20, 160) * DAY + randInt(rand, 0, 1439) * MIN;
			if (to !== null && to > END) to = last ? null : END;
			list.push({ from, to, price: pence });
			if (k > 0) changes.push(from);
			if (to === null || to >= END) break;
			// Usually the next price starts when this one ends; now and then the product is off sale first.
			from = rand() < 0.15 ? to + randInt(rand, 5, 60) * DAY : to;
			pence = rand() < 0.3 ? Math.round(pence * 0.8) : pence + randInt(rand, -200, 600);
			if (pence < 250) pence = 250;
		}
		periods.set(product, list);
		for (const p of list) {
			history.push(
				`(${product}, ${(p.price / 100).toFixed(2)}, '${pgTimestamp(new Date(p.from))}', ${p.to === null ? 'NULL' : `'${pgTimestamp(new Date(p.to))}'`})`
			);
		}
	}

	const inForce = (t: number) =>
		[...periods.keys()].filter((id) => periods.get(id)!.some((p) => p.from <= t && (p.to === null || t < p.to)));

	const orders: string[] = [];
	const items: string[] = [];
	for (let i = 0; i < 900; i++) {
		const order = 1000 + i;
		let t: number;
		let candidates: number[];
		do {
			t = rand() < 0.08 ? changes[randInt(rand, 0, changes.length - 1)] : START + Math.floor((rand() * (END - START)) / 1000) * 1000;
			candidates = inForce(t);
		} while (candidates.length === 0);
		orders.push(`(${order}, ${randInt(rand, 1, 500)}, '${pgTimestamp(new Date(t))}')`);
		const lines = Math.min(randInt(rand, 1, 4), candidates.length);
		for (let l = 0; l < lines; l++) {
			const j = randInt(rand, l, candidates.length - 1);
			[candidates[l], candidates[j]] = [candidates[j], candidates[l]];
			items.push(`(${order}, ${candidates[l]}, ${rand() < 0.8 ? 1 : randInt(rand, 2, 6)})`);
		}
	}

	return (
		`INSERT INTO price_history VALUES\n${history.join(',\n')};\n` +
		`INSERT INTO orders VALUES\n${orders.join(',\n')};\n` +
		`INSERT INTO order_items VALUES\n${items.join(',\n')};\n`
	);
}

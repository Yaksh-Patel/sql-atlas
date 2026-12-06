// Generated test: 600 orders and about 1,800 lines over 30 products, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Six hundred orders with mixed statuses, split lines and products that tend to sell together: catches wrong grain, double-counted pairs and slow approaches.';

const STATUSES = [
	'delivered', 'delivered', 'delivered', 'delivered', 'delivered', 'delivered', 'delivered',
	'shipped', 'pending', 'cancelled', 'returned'
] as const;

// Products that are often bought together: a basket starts from one of these, or from random picks.
const BUNDLES = [
	[100, 101, 102],
	[105, 106],
	[110, 111, 112, 113],
	[118, 119],
	[124, 125, 126]
] as const;

export default function generate(): string {
	const rand = seededRandom(20261206);
	const orders: string[] = [];
	const lines: string[] = [];
	for (let id = 1000; id < 1600; id++) {
		orders.push(`(${id}, ${randInt(rand, 1, 240)}, '${pick(rand, STATUSES)}')`);
		const basket = new Set<number>();
		if (rand() < 0.45) {
			const bundle = pick(rand, BUNDLES);
			for (const p of bundle) if (rand() < 0.7) basket.add(p);
		}
		for (let k = randInt(rand, basket.size ? 0 : 1, 3); k > 0; k--) basket.add(randInt(rand, 100, 129));
		for (const p of basket) {
			const price = (randInt(rand, 250, 9000) / 100).toFixed(2);
			lines.push(`(${id}, ${p}, ${randInt(rand, 1, 4)}, ${price})`);
			// Now and then a product is split over a second line.
			if (rand() < 0.08) lines.push(`(${id}, ${p}, 1, ${price})`);
		}
	}
	return `INSERT INTO orders VALUES\n${orders.join(',\n')};\nINSERT INTO order_items VALUES\n${lines.join(',\n')};\n`;
}

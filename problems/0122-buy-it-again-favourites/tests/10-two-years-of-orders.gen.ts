// Generated test: about 200 customers, 60 products and 1,800 orders over two years, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two years of orders';
export const checks =
	'About 200 customers and 1,800 orders from 2024 and 2025 with every status, split lines, prices that change, and customers who return to anything from none to a dozen products; ids do not follow time.';

const ADJECTIVES = ['Oak', 'Linen', 'Brass', 'Speckled', 'Woven', 'Glazed', 'Copper', 'Recycled', 'Pressed', 'Walnut'];
const NOUNS = ['jug', 'lantern', 'notebook', 'planter', 'bowl', 'cushion'];

export default function generate(): string {
	const rand = seededRandom(122_2025);
	const products = ADJECTIVES.flatMap((a) => NOUNS.map((n) => `${a} ${n}`)).map((name, i) => ({
		id: 100 + i,
		name,
		cents: randInt(rand, 2, 120) * 50
	}));
	const orders: string[] = [];
	const items: string[] = [];
	// Shuffled order ids, so a lower id is not an earlier order.
	const ids = Array.from({ length: 1800 }, (_, i) => 1000 + i);
	for (let i = ids.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[ids[i], ids[j]] = [ids[j], ids[i]];
	}
	const usual = Array.from({ length: 200 }, () => Array.from({ length: randInt(rand, 1, 14) }, () => pick(rand, products)));
	for (const id of ids) {
		const customer = randInt(rand, 1, 200);
		const status = rand() < 0.7 ? 'delivered' : pick(rand, ['pending', 'shipped', 'cancelled', 'returned']);
		const at = new Date(Date.UTC(2024, 0, 1) + randInt(rand, 0, 730 * 86_400 - 1) * 1000);
		orders.push(`(${id}, ${customer}, '${status}', '${pgTimestamp(at)}')`);
		const chosen = new Set(
			Array.from({ length: randInt(rand, 1, 5) }, () => (rand() < 0.8 ? pick(rand, usual[customer - 1]) : pick(rand, products)))
		);
		for (const p of chosen) {
			const price = ((rand() < 0.2 ? p.cents + 50 : p.cents) / 100).toFixed(2);
			for (let k = rand() < 0.1 ? 2 : 1; k > 0; k--) items.push(`(${id}, ${p.id}, ${randInt(rand, 1, 4)}, ${price})`);
		}
	}
	return [
		`INSERT INTO products VALUES\n${products.map((p) => `(${p.id}, '${p.name}')`).join(',\n')};`,
		`INSERT INTO orders VALUES\n${orders.join(',\n')};`,
		`INSERT INTO order_items VALUES\n${items.join(',\n')};\n`
	].join('\n\n');
}

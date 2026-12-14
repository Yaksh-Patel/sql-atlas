// Generated test: about 180 products from 28 suppliers and 1,300 orders over 2023 to 2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 1,300 orders from 2023 to 2025 with every status and one to four lines each, 28 suppliers (some in two categories) and five categories; in each category a supplier is lifted to tie the third-placed one on sales, and four lighting newcomers tie on both sales and units just behind the leader: catches failed orders and other years counted, lines or orders counted as units, ranking across categories, and ties handled the wrong way at scale.';

const CATEGORIES = ['kitchen', 'lighting', 'textiles', 'stationery', 'garden'] as const;
const NOUNS = ['jug', 'lamp', 'throw', 'notebook', 'planter', 'tray', 'shade', 'mug', 'cushion', 'card set', 'bowl', 'lantern'] as const;
const ADJECTIVES = ['Oak', 'Linen', 'Brass', 'Speckled', 'Woven', 'Glazed', 'Copper', 'Recycled', 'Hand-thrown', 'Pressed'] as const;
const DAY = 86_400_000;

type Product = { id: number; category: string; supplier: number; cents: number };

export default function generate(): string {
	const rand = seededRandom(110_2024);
	const products: Product[] = [];
	const productRows: string[] = [];
	const orderRows: string[] = [];
	const itemRows: string[] = [];
	// 2024 sales and units from shipped and delivered orders, per category and supplier (in cents).
	const totals = new Map<string, { cents: number; units: number }>();

	let productId = 100;
	for (let supplier = 1; supplier <= 24; supplier++) {
		const home = CATEGORIES[(supplier - 1) % CATEGORIES.length];
		const categories = rand() < 0.3 ? [home, pick(rand, CATEGORIES.filter((c) => c !== home))] : [home];
		for (const category of categories) {
			const count = category === home ? randInt(rand, 4, 9) : randInt(rand, 1, 3);
			for (let k = 0; k < count; k++) {
				const cents = randInt(rand, 3, 160) * 50;
				products.push({ id: productId, category, supplier, cents });
				productRows.push(`(${productId}, '${pick(rand, ADJECTIVES)} ${pick(rand, NOUNS)}', '${category}', ${supplier}, ${(cents / 100).toFixed(2)})`);
				productId++;
			}
		}
	}

	let orderId = 1000;
	const addOrder = (status: string, at: number, lines: { product: Product; quantity: number; cents: number }[]) => {
		const id = orderId++;
		orderRows.push(`(${id}, ${randInt(rand, 1, 900)}, '${status}', '${pgTimestamp(new Date(at))}')`);
		const year = new Date(at).getUTCFullYear();
		for (const line of lines) {
			itemRows.push(`(${id}, ${line.product.id}, ${line.quantity}, ${(line.cents / 100).toFixed(2)})`);
			if (year === 2024 && (status === 'shipped' || status === 'delivered')) {
				const key = `${line.product.category}|${line.product.supplier}`;
				const t = totals.get(key) ?? { cents: 0, units: 0 };
				t.cents += line.quantity * line.cents;
				t.units += line.quantity;
				totals.set(key, t);
			}
		}
	};
	const randomLines = () => {
		const n = rand() < 0.45 ? 1 : randInt(rand, 2, 4);
		const chosen = new Set<Product>();
		// Often several products from one supplier in the same order.
		const anchor = pick(rand, products);
		chosen.add(anchor);
		while (chosen.size < n) {
			const sameSupplier = products.filter((p) => p.supplier === anchor.supplier);
			chosen.add(rand() < 0.5 ? pick(rand, sameSupplier) : pick(rand, products));
		}
		return [...chosen].map((product) => ({
			product,
			quantity: rand() < 0.6 ? randInt(rand, 1, 3) : randInt(rand, 4, 12),
			cents: rand() < 0.2 ? Math.round(product.cents * 0.85) : product.cents
		}));
	};
	const randomStatus = () => {
		const r = rand();
		return r < 0.6 ? 'delivered' : r < 0.75 ? 'shipped' : r < 0.85 ? 'cancelled' : r < 0.93 ? 'returned' : 'pending';
	};

	for (let i = 0; i < 1_300; i++) {
		const at = Date.UTC(2023, 0, 1) + randInt(rand, 0, 3 * 365 - 1) * DAY + randInt(rand, 0, 86_399) * 1000;
		addOrder(randomStatus(), at, randomLines());
	}
	// Orders on the edges of 2024.
	for (const at of ['2023-12-31T23:59:59Z', '2024-01-01T00:00:00Z', '2024-12-31T18:30:00Z', '2024-12-31T23:59:59Z', '2025-01-01T00:00:00Z']) {
		for (let k = 0; k < 3; k++) addOrder('delivered', Date.parse(at), randomLines());
	}

	// In each category, lift the fourth-placed supplier to exactly the third-placed one's sales with one more line.
	for (const category of CATEGORIES) {
		const ranked = [...totals.entries()]
			.filter(([key]) => key.startsWith(`${category}|`))
			.map(([key, t]) => ({ supplier: Number(key.split('|')[1]), ...t }))
			.sort((a, b) => b.cents - a.cents || b.units - a.units || a.supplier - b.supplier);
		if (ranked.length < 4) continue;
		const [third, fourth] = [ranked[2], ranked[3]];
		const gap = third.cents - fourth.cents;
		const product = products.find((p) => p.category === category && p.supplier === fourth.supplier)!;
		// Split the gap over a few units so the lifted supplier sometimes passes on units, sometimes not.
		const quantity = [1, 2, 4, 5].find((q) => gap % q === 0 && gap / q <= 90_000 && gap / q > 0);
		if (quantity === undefined) continue;
		addOrder('delivered', Date.UTC(2024, 8, 10, 12), [{ product, quantity, cents: gap / quantity }]);
	}

	// Four newcomer suppliers in lighting with one big product each, tied on both sales and units
	// (6,000.00 over 40 units), bought in different splits: only the two lowest ids get a place (second and third).
	for (const [supplier, splits] of [[27, [40]], [25, [25, 15]], [28, [10, 30]], [26, [20, 12, 8]]] as const) {
		const product: Product = { id: productId++, category: 'lighting', supplier, cents: 15_000 };
		products.push(product);
		productRows.push(`(${product.id}, 'Statement ${pick(rand, NOUNS)}', 'lighting', ${supplier}, 150.00)`);
		splits.forEach((quantity, k) => addOrder(k % 2 ? 'shipped' : 'delivered', Date.UTC(2024, 2 + 3 * k, 5 + supplier, 10), [{ product, quantity, cents: 15_000 }]));
	}

	return (
		`INSERT INTO products VALUES\n${productRows.join(',\n')};\n\n` +
		`INSERT INTO orders VALUES\n${orderRows.join(',\n')};\n\n` +
		`INSERT INTO order_items VALUES\n${itemRows.join(',\n')};\n`
	);
}

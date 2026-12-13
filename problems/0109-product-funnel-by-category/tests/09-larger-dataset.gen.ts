// Generated test: about 320 products and a few thousand product-page events from 2023 to 2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 320 products (some with no category, many with no events) and a few thousand events over 2023 to 2025, with repeat views and purchases; garden had nothing in 2025: catches counting events, losing products or categories, the wrong year and the blank rate at scale.';

const CATEGORIES = ['kitchen', 'lighting', 'textiles', 'stationery', 'garden'] as const;
const NOUNS = ['jug', 'lamp', 'throw', 'notebook', 'planter', 'tray', 'shade', 'mug', 'cushion', 'card set', 'bowl', 'lantern'] as const;
const ADJECTIVES = ['Oak', 'Linen', 'Brass', 'Speckled', 'Woven', 'Glazed', 'Copper', 'Recycled', 'Hand-thrown', 'Pressed'] as const;
const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(109_2025);
	const products: string[] = [];
	const events: string[] = [];
	const event = (product: number, customer: number | null, type: string, at: number) => {
		events.push(`(${0}, ${product}, ${customer ?? 'NULL'}, '${type}', '${pgTimestamp(new Date(at))}')`);
	};
	for (let id = 100; id < 420; id++) {
		const category = rand() < 0.05 ? null : pick(rand, CATEGORIES);
		const price = (randInt(rand, 30, 15_000) / 100).toFixed(2);
		products.push(`(${id}, '${pick(rand, ADJECTIVES)} ${pick(rand, NOUNS)}', ${category ? `'${category}'` : 'NULL'}, ${price})`);
		if (rand() < 0.25) continue; // never shown to anyone
		// Garden was off the site for 2025: its events stop at the end of 2024.
		const lastYear = category === 'garden' ? 2024 : 2025;
		const popularity = rand() < 0.1 ? randInt(rand, 15, 40) : randInt(rand, 1, 8);
		const buyChance = rand() * 0.6;
		for (let v = 0; v < popularity; v++) {
			const year = randInt(rand, 2023, lastYear);
			// A day and a time early enough that the visit's follow-ups stay on the same day.
			const day = Date.UTC(year, 0, 1) + randInt(rand, 0, 364) * DAY;
			const at = day + randInt(rand, 0, 22 * 3_600) * 1000;
			const customer = rand() < 0.2 ? null : randInt(rand, 1, 900);
			event(id, customer, 'view', at);
			if (rand() < 0.1) event(id, customer, 'view', at + randInt(rand, 0, 600) * 1000);
			if (rand() < 0.08) event(id, customer, 'wishlist_add', at + randInt(rand, 1, 300) * 1000);
			const basket = rand() < buyChance + 0.15;
			if (basket) event(id, customer, 'basket_add', at + randInt(rand, 30, 900) * 1000);
			if (rand() < (basket ? buyChance + 0.2 : buyChance * 0.3)) event(id, customer, 'purchase', at + randInt(rand, 900, 3_000) * 1000);
		}
		// Now and then a wishlist add on a later day, with no view.
		if (rand() < 0.1) event(id, null, 'wishlist_add', Date.UTC(lastYear, 5, 1) + randInt(rand, 0, 150 * 86_400) * 1000);
	}
	// Event ids are shuffled so they don't follow time.
	const order = events.map((_, i) => i + 1);
	for (let i = order.length - 1; i > 0; i--) {
		const j = Math.floor(rand() * (i + 1));
		[order[i], order[j]] = [order[j], order[i]];
	}
	const rows = events.map((row, i) => row.replace('(0,', `(${order[i]},`));
	return `INSERT INTO products VALUES\n${products.join(',\n')};\n\nINSERT INTO product_events VALUES\n${rows.join(',\n')};\n`;
}

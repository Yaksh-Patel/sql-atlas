// Generated test: 300 items and 500 bundles nested up to four levels deep (about 1,500 component rows), from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger catalogue';
export const checks = '300 items and 500 bundles nested up to four levels deep, with shared inner bundles, a few empty bundles and a few unpriced items: catches walks that stop early, lost routes and slow approaches.';

const ITEM_WORDS = ['Linen', 'Oak', 'Brass', 'Stoneware', 'Wool', 'Rattan', 'Copper', 'Glass', 'Cotton', 'Slate'] as const;
const ITEM_THINGS = ['napkin', 'coaster', 'mug', 'candle', 'notebook', 'bowl', 'throw', 'trivet', 'vase', 'planter', 'tray', 'jar'] as const;
const BUNDLE_WORDS = ['Cosy', 'Garden', 'Supper', 'Studio', 'Weekend', 'Harvest', 'Morning', 'Fireside'] as const;
const BUNDLE_THINGS = ['set', 'box', 'hamper', 'kit', 'parcel', 'chest'] as const;

export default function generate(): string {
	const rand = seededRandom(53_2026_12);
	const products: string[] = [];
	const components: string[] = [];

	// Items 100–399; four of them have no price yet and are used only rarely.
	const priced: number[] = [];
	const unpriced: number[] = [];
	for (let id = 100; id <= 399; id++) {
		const noPrice = id % 75 === 0;
		(noPrice ? unpriced : priced).push(id);
		const price = noPrice ? 'NULL' : (randInt(rand, 50, 6_000) / 100).toFixed(2);
		products.push(`(${id}, '${pick(rand, ITEM_WORDS)} ${pick(rand, ITEM_THINGS)}', 'item', ${price})`);
	}

	// Bundles 400–899 in four levels; a bundle only holds bundles from lower levels, so there are no cycles.
	const levels: number[][] = [[], [], [], []];
	for (let id = 400; id <= 899; id++) {
		const level = id < 600 ? 0 : id < 750 ? 1 : id < 850 ? 2 : 3;
		products.push(`(${id}, '${pick(rand, BUNDLE_WORDS)} ${pick(rand, BUNDLE_THINGS)}', 'bundle', ${(randInt(rand, 1_000, 30_000) / 100).toFixed(2)})`);
		const used = new Set<number>();
		const count = rand() < 0.04 ? 0 : randInt(rand, 1, 5);
		for (let k = 0; k < count; k++) {
			let component: number;
			let quantity: number;
			if (level > 0 && rand() < 0.5) {
				component = pick(rand, levels[randInt(rand, 0, level - 1)]);
				quantity = randInt(rand, 1, 3);
			} else {
				component = rand() < 0.01 ? pick(rand, unpriced) : pick(rand, priced);
				quantity = randInt(rand, 1, 4);
			}
			if (used.has(component)) continue;
			used.add(component);
			components.push(`(${id}, ${component}, ${quantity})`);
		}
		levels[level].push(id);
	}

	return `INSERT INTO products VALUES\n${products.join(',\n')};\nINSERT INTO bundle_components VALUES\n${components.join(',\n')};\n`;
}

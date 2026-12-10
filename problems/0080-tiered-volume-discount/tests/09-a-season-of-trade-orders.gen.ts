// Generated test: 600 trade order lines against four tiers, from a fixed seed.
import { randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A season of trade orders';
export const checks = '600 trade lines from 1 to 400 units at prices from 0.85 to 60.00, against four tiers (3%, 7%, 11% and an open 16% from unit 250): catches flat rates, off-by-one bands, the open top tier, dropped small lines and rounding drift at scale.';

export default function generate(): string {
	const rand = seededRandom(80122026);
	const tiers = ['(1, 10, 29, 3)', '(2, 30, 99, 7)', '(3, 100, 249, 11)', '(4, 250, NULL, 16)'];
	const lines: string[] = [];
	let order = 1000;
	for (let line = 5000; line < 5600; line++) {
		if (rand() < 0.35) order++;
		// Mostly small and mid-sized lines, with a long tail of bulk orders.
		const quantity = rand() < 0.3 ? randInt(rand, 1, 12) : rand() < 0.8 ? randInt(rand, 10, 120) : randInt(rand, 100, 400);
		const price = (randInt(rand, 85, 6000) / 100).toFixed(2);
		lines.push(`(${line}, ${order}, ${randInt(rand, 100, 160)}, ${quantity}, ${price})`);
	}
	return `INSERT INTO volume_tiers VALUES\n${tiers.join(',\n')};\nINSERT INTO trade_lines VALUES\n${lines.join(',\n')};\n`;
}

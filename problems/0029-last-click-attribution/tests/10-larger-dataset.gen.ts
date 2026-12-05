// Generated test: two months of clicks and orders for 300 visitors, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Two months of clicks and orders for 300 visitors (about 1,400 clicks and 500 orders): catches fan-out, wrong window ends and slow approaches.';

const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(20261206);
	const start = Date.UTC(2025, 2, 1); // 1 March 2025
	const clicks: string[] = [];
	const orders: string[] = [];
	let clickId = 10000;
	let orderId = 80000;
	const money = () => (randInt(rand, 900, 25000) / 100).toFixed(2);
	const click = (campaign: number, visitor: number, at: number, bot: boolean) =>
		clicks.push(`(${clickId++}, ${campaign}, ${visitor}, '${pgTimestamp(new Date(at))}', ${bot})`);
	const order = (visitor: number | null, at: number) =>
		orders.push(`(${orderId++}, ${visitor ?? 'NULL'}, '${pgTimestamp(new Date(at))}', ${money()})`);

	for (let visitor = 1000; visitor < 1300; visitor++) {
		const favourites = [randInt(rand, 1, 12), randInt(rand, 1, 12), randInt(rand, 1, 12)];
		const times: number[] = [];
		for (let k = randInt(rand, 0, 9); k > 0; k--) {
			const at = start + randInt(rand, 0, 60 * 86_400 - 1) * 1000;
			const campaign = favourites[randInt(rand, 0, 2)];
			const bot = rand() < 0.12;
			click(campaign, visitor, at, bot);
			if (!bot) times.push(at);
			// Now and then a second click from another campaign at the very same second.
			if (rand() < 0.08) click(randInt(rand, 1, 12), visitor, at, rand() < 0.3);
		}
		for (let k = randInt(rand, 0, 3); k > 0; k--) {
			const r = rand();
			if (times.length > 0 && r < 0.55) {
				// Shortly after one of the visitor's valid clicks: same second, minutes, or up to ten days later.
				const base = times[randInt(rand, 0, times.length - 1)];
				const gap = rand() < 0.15 ? 0 : randInt(rand, 1, 10 * 86_400);
				order(visitor, base + gap * 1000);
			} else if (times.length > 0 && r < 0.65) {
				// Exactly 7 days after a click, or one second beyond.
				const base = times[randInt(rand, 0, times.length - 1)];
				order(visitor, base + 7 * DAY + (rand() < 0.5 ? 0 : 1000));
			} else {
				order(visitor, start + randInt(rand, 0, 60 * 86_400 - 1) * 1000);
			}
		}
	}
	for (let k = 0; k < 40; k++) order(null, start + randInt(rand, 0, 60 * 86_400 - 1) * 1000);

	return `INSERT INTO clicks VALUES\n${clicks.join(',\n')};\n\nINSERT INTO orders VALUES\n${orders.join(',\n')};\n`;
}

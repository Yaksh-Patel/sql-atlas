// Generated test: four months of central-stores traffic for six items, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Four months of stores';
export const checks =
	'Six items over four months: about 160 lots and 360 dispatches with ids out of time order, lots arriving together, dispatches leaving together, dispatches running through up to several lots and ending on lot boundaries: catches every ordering, partition and range mistake at scale.';

const HOUR = 3_600_000;
const DAY = 24 * HOUR;
const ITEMS: [string, number, number][] = [
	// code, typical unit cost in pence, typical lot size
	['PAL-EUR', 1300, 30],
	['WRAP-500', 1900, 15],
	['TAPE-48', 240, 36],
	['BOX-M', 90, 60],
	['TIE-300', 320, 20],
	['LBL-ROLL', 420, 12]
];

const shuffled = (rand: () => number, from: number, n: number) => {
	const ids: number[] = [];
	for (let k = 0; k < n; k++) ids.push(from + k * 3 + randInt(rand, 0, 2));
	for (let k = ids.length - 1; k > 0; k--) {
		const j = randInt(rand, 0, k);
		[ids[k], ids[j]] = [ids[j], ids[k]];
	}
	return ids;
};

export default function generate(): string {
	const rand = seededRandom(104202501);
	const lotIds = shuffled(rand, 1000, 400);
	const dispatchIds = shuffled(rand, 5000, 1200);
	const lots: string[] = [];
	const dispatches: string[] = [];
	const start = Date.UTC(2025, 0, 6);
	for (const [code, pence, size] of ITEMS) {
		let onHand = 0;
		let day = 0;
		while (day < 120) {
			// A delivery day: one lot, sometimes two on the same lorry (same moment).
			const at = start + day * DAY + randInt(rand, 9, 15) * HOUR;
			const count = rand() < 0.2 ? 2 : 1;
			for (let k = 0; k < count; k++) {
				const qty = randInt(rand, Math.ceil(size / 4), size * 2);
				const cost = (randInt(rand, Math.round(pence * 0.9), Math.round(pence * 1.1)) / 100).toFixed(2);
				lots.push(`(${lotIds.pop()}, '${code}', '${pgTimestamp(new Date(at))}', ${qty}, ${cost})`);
				onHand += qty;
			}
			// Dispatches on the following mornings until the next delivery.
			const gap = randInt(rand, 2, 9);
			for (let d = 1; d <= gap; d++) {
				if (rand() < 0.5 || onHand === 0) continue;
				const sends = rand() < 0.15 ? 2 : 1;
				const at = start + (day + d) * DAY + 7 * HOUR + randInt(rand, 0, 5) * 10 * 60_000;
				for (let k = 0; k < sends && onHand > 0; k++) {
					const qty = randInt(rand, 1, Math.min(onHand, Math.round(size * 1.5)));
					dispatches.push(`(${dispatchIds.pop()}, '${code}', ${randInt(rand, 1, 8)}, '${pgTimestamp(new Date(at))}', ${qty})`);
					onHand -= qty;
				}
			}
			day += gap;
		}
	}
	return (
		`INSERT INTO stock_lots VALUES\n${lots.join(',\n')};\n` +
		`INSERT INTO stock_dispatches VALUES\n${dispatches.join(',\n')};\n`
	);
}

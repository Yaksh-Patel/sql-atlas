// Generated test: about 700 visitors, their touches and orders over 2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A year of touches';
export const checks =
	'About 700 visitors with 6,000 touches and 1,600 orders over 2025: repeat buyers sharing touches, touches after orders, touches older than 30 days, cookie-blocked orders and orders with no touches: catches wrong windows, lost orders and rounding drift at scale.';

const CHANNELS = ['search', 'social', 'email', 'display', 'video'] as const;
const DAY = 86_400_000;
const FIRST = Date.UTC(2025, 0, 1);
const LAST = Date.UTC(2025, 11, 31, 23, 0, 0);

export default function generate(): string {
	const rand = seededRandom(105_2025);
	const touches: string[] = [];
	const orders: string[] = [];
	const at = (from: number, to: number) => from + Math.floor((rand() * (to - from)) / 1000) * 1000;
	const total = () => (randInt(rand, 800, 15_000) / 100).toFixed(2);

	for (let i = 0; i < 700; i++) {
		const visitor = 1001 + i;
		// Each visitor is active for a stretch of the year and leans on one or two channels.
		const from = at(FIRST, LAST - 30 * DAY);
		const to = Math.min(LAST, from + randInt(rand, 20, 200) * DAY);
		const favourite = pick(rand, CHANNELS);
		for (let n = randInt(rand, 0, 16); n > 0; n--) {
			touches.push(`${visitor}, '${rand() < 0.5 ? favourite : pick(rand, CHANNELS)}', '${pgTimestamp(new Date(at(from, to)))}'`);
		}
		for (let n = randInt(rand, 0, 4); n > 0; n--) {
			orders.push(`${visitor}, '${pgTimestamp(new Date(at(from, to)))}', ${total()}`);
		}
	}
	// Cookie-blocked orders.
	for (let n = 0; n < 60; n++) orders.push(`NULL, '${pgTimestamp(new Date(at(FIRST, LAST)))}', ${total()}`);

	// Shuffle, then number: ids say nothing about time.
	const shuffle = (rows: string[]) => {
		for (let i = rows.length - 1; i > 0; i--) {
			const j = randInt(rand, 0, i);
			[rows[i], rows[j]] = [rows[j], rows[i]];
		}
		return rows;
	};
	const touchRows = shuffle(touches).map((t, i) => `(${900001 + i}, ${t})`);
	const orderRows = shuffle(orders).map((o, i) => `(${80001 + i}, ${o})`);
	return [
		`INSERT INTO touches VALUES\n${touchRows.join(',\n')};`,
		``,
		`INSERT INTO orders VALUES\n${orderRows.join(',\n')};`,
		``
	].join('\n');
}

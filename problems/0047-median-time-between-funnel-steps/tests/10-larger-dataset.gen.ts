// Generated test: two months of site events for 600 visitors, all on whole minutes, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'Two months of events for 600 visitors (about 3,000 rows) with repeats, skipped steps, steps out of order and gaps of exactly 7 days: catches each rule at scale.';

const MINUTE = 60_000;
const DAY = 1_440 * MINUTE;
const NOISE = ['page_view', 'basket_add'] as const;

export default function generate(): string {
	const rand = seededRandom(47202612);
	const start = Date.UTC(2025, 2, 1); // 1 March 2025
	const rows: string[] = [];
	const event = (visitor: number, type: string, at: number) => rows.push(`${visitor}, '${type}', '${pgTimestamp(new Date(at))}'`);
	/** A gap in whole minutes: mostly minutes or hours, sometimes days, now and then exactly at or just past 7 days. */
	const gap = (maxDays: number) => {
		const r = rand();
		if (r < 0.45) return randInt(rand, 0, 90) * MINUTE;
		if (r < 0.75) return randInt(rand, 1, 48 * 60) * MINUTE;
		return randInt(rand, 0, maxDays * 1_440) * MINUTE;
	};

	for (let visitor = 1000; visitor < 1600; visitor++) {
		const t1 = start + randInt(rand, 0, 50 * 1_440) * MINUTE;
		const clicked = rand() < 0.85;
		if (clicked) {
			event(visitor, 'ad_click', t1);
			// Repeat clicks after the first one.
			for (let k = rand() < 0.3 ? randInt(rand, 1, 3) : 0; k > 0; k--) event(visitor, 'ad_click', t1 + gap(6));
		}
		for (let k = randInt(rand, 0, 2); k > 0; k--) event(visitor, pick(rand, NOISE), t1 + gap(3));

		if (rand() < 0.35) continue; // never signs up
		const r = rand();
		let t2: number;
		if (r < 0.08) t2 = t1 - randInt(rand, 1, 5 * 1_440) * MINUTE; // signed up before the first click
		else if (r < 0.14) t2 = t1 + 7 * DAY + (rand() < 0.5 ? 0 : MINUTE); // right on the edge
		else t2 = t1 + gap(9);
		event(visitor, 'signup', t2);
		if (rand() < 0.1) event(visitor, 'signup', t2 + randInt(rand, 0, 600) * MINUTE); // duplicate signup

		if (rand() < 0.4) continue; // never buys
		const q = rand();
		let t3: number;
		if (q < 0.08) t3 = t2 - randInt(rand, 1, 300) * MINUTE; // guest purchase before the signup
		else if (q < 0.16) t3 = Math.max(t2, t1 + 7 * DAY + (rand() < 0.5 ? 0 : MINUTE)); // edge of the window
		else t3 = t2 + gap(8);
		event(visitor, 'purchase', t3);
		for (let k = rand() < 0.3 ? randInt(rand, 1, 2) : 0; k > 0; k--) event(visitor, 'purchase', t3 + gap(10));
	}
	// Guest purchases with no signup, from visitors who did or did not click.
	for (let visitor = 1600; visitor < 1660; visitor++) {
		const t = start + randInt(rand, 0, 50 * 1_440) * MINUTE;
		if (rand() < 0.6) event(visitor, 'ad_click', t);
		event(visitor, 'purchase', t + gap(5));
	}
	const body = rows.map((r, i) => `(${i + 1}, ${r})`);
	return `INSERT INTO site_events VALUES\n${body.join(',\n')};\n`;
}

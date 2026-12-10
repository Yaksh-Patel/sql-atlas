// Generated test: about 3,000 subscriptions from January 2023 to a mid-August 2025 cut-off, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three years of sign-ups';
export const checks =
	'About 3,000 subscriptions over 2023 to mid-August 2025, with returning viewers, plan switches, a busy autumn, sign-ups on both cut-off days at all hours and on the midnight after last year\'s: catches the full last year, a cut-off at the latest time of day, missing the cut-off day, integer division and the wrong grain at scale.';

const DAY = 86_400_000;
const START = Date.UTC(2023, 0, 1);
const CUT = Date.UTC(2025, 7, 17); // 17 August 2025: the last day with sign-ups
const LAST_CUT = Date.UTC(2024, 7, 17);
const PLANS = ['basic', 'standard', 'premium'] as const;

export default function generate(): string {
	const rand = seededRandom(82_2025);
	const rows: string[] = [];
	let id = 10_000;
	let viewers = 0;
	const add = (t: number, plan: string, viewer?: number) => {
		const v = viewer ?? ++viewers;
		rows.push(`(${id++}, ${v}, '${plan}', '${pgTimestamp(new Date(t))}')`);
	};
	const days = Math.round((CUT - START) / DAY);
	for (let d = 0; d < days; d++) {
		const t = START + d * DAY;
		const month = new Date(t).getUTCMonth();
		const year = new Date(t).getUTCFullYear();
		// Each tier grows at its own pace, with a busier autumn.
		const season = month >= 8 && month <= 10 ? 1.8 : 1;
		const base = { basic: 1.6, standard: year === 2025 ? 1.0 : 1.3, premium: 0.35 * (1 + (year - 2023) * 0.6) };
		for (const plan of PLANS) {
			const expected = base[plan] * season;
			let n = Math.floor(expected);
			if (rand() < expected - n) n++;
			for (let k = 0; k < n; k++) {
				const second = rand() < 0.04 ? (rand() < 0.5 ? 0 : 86_399) : randInt(rand, 0, 86_399);
				// One in six is a returning viewer or a plan switch: an earlier viewer id.
				const viewer = viewers > 50 && rand() < 1 / 6 ? randInt(rand, 1, viewers) : undefined;
				add(t + second * 1000, plan, viewer);
			}
		}
	}
	// Both cut-off days at all hours (the latest at 14:07:33), and the midnight after last year's.
	for (const [plan, hms] of [
		['basic', 0],
		['standard', 9 * 3600 + 12 * 60],
		['premium', 14 * 3600 + 7 * 60 + 33]
	] as const)
		add(CUT + hms * 1000, plan);
	for (const [plan, hms] of [
		['basic', 14 * 3600 + 7 * 60 + 34],
		['premium', 21 * 3600],
		['standard', 86_399]
	] as const)
		add(LAST_CUT + hms * 1000, plan);
	add(LAST_CUT + DAY, 'premium');
	add(LAST_CUT + DAY, 'basic');
	// Shuffle so ids and the physical row order say nothing about time.
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return [
		`INSERT INTO plans VALUES\n    ('basic', 1),\n    ('standard', 2),\n    ('premium', 4);`,
		``,
		`INSERT INTO subscriptions VALUES\n${rows.join(',\n')};`,
		``
	].join('\n');
}

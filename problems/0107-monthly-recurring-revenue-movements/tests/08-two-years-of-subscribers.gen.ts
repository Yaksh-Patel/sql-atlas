// Generated test: about 300 viewers subscribing, renewing, changing plan, stopping and coming back from June 2023 to June 2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two years of subscribers';
export const checks =
	'About 300 viewers over 25 months (June 2023 to June 2025) with trials, monthly renewals on the same day (the last day in shorter months), mid-month upgrades, downgrades at renewal, refunds, gaps of one month or many (some across New Year), comebacks within a month and trials cancelled before any charge: catches every movement rule together and slow approaches.';

const DAY = 86_400_000;
const FIRST = Date.UTC(2023, 5, 1);
const END = Date.UTC(2025, 6, 1); // no charge on or after 1 July 2025
const PLANS = ['basic', 'standard', 'premium'] as const;
const PRICE = { basic: 599, standard: 1099, premium: 1599 } as const;

/** The renewal k months after `anchor`: same day of the month, or the month's last day when it is shorter. */
const renewal = (anchor: number, k: number) => {
	const d = new Date(anchor);
	const y = d.getUTCFullYear();
	const m = d.getUTCMonth() + k;
	const last = new Date(Date.UTC(y, m + 1, 0)).getUTCDate();
	return Date.UTC(y, m, Math.min(d.getUTCDate(), last), d.getUTCHours(), d.getUTCMinutes(), d.getUTCSeconds());
};

export default function generate(): string {
	const rand = seededRandom(107_2025);
	const subs: string[] = [];
	const pays: string[] = [];
	let subId = 100;
	const minute = (t: number) => t - (t % 60_000);

	for (let viewer = 1; viewer <= 300; viewer++) {
		let t = minute(FIRST + Math.floor(rand() * (END - 40 * DAY - FIRST)));
		let plan: (typeof PLANS)[number] = pick(rand, PLANS);
		let firstEver = true;
		while (t < END) {
			const sub = subId++;
			subs.push(`(${sub}, ${viewer}, '${plan}', '${pgTimestamp(new Date(t))}')`);
			// Only a viewer's first subscription has a trial; 8% cancel during it.
			const anchor = firstEver ? t + randInt(rand, 0, 30) * DAY : t;
			if (firstEver && rand() < 0.08) {
				firstEver = false;
				t = minute(t + randInt(rand, 20, 200) * DAY);
				plan = pick(rand, PLANS);
				if (rand() < 0.5) continue;
				break;
			}
			firstEver = false;
			let next: number | null = null; // start of the next subscription, if any
			let comeback = false;
			for (let k = 0; ; k++) {
				const at = renewal(anchor, k);
				if (at >= END) break;
				pays.push(`${sub}, '${pgTimestamp(new Date(at))}', ${PRICE[plan]}`);
				if (rand() < 0.03) pays.push(`${sub}, '${pgTimestamp(new Date(at + randInt(rand, 1, 6) * DAY + 3_600_000))}', ${-PRICE[plan]}`);
				const r = rand();
				if (r < 0.06) {
					// Cancel; 40% come back later (a new subscription), sometimes in the same month.
					if (rand() < 0.4) next = minute(at + randInt(rand, 5, 240) * DAY + randInt(rand, 1, 600) * 60_000);
					comeback = true;
					break;
				}
				if (r < 0.1 && plan !== 'premium') {
					// Upgrade mid-cycle: charged at once, the old subscription stops.
					next = minute(at + randInt(rand, 1, 25) * DAY + randInt(rand, 1, 600) * 60_000);
					plan = plan === 'basic' ? pick(rand, ['standard', 'premium'] as const) : 'premium';
					break;
				}
				if (r < 0.13 && plan !== 'basic') {
					// Downgrade from the next renewal.
					next = renewal(anchor, k + 1);
					plan = plan === 'premium' ? pick(rand, ['basic', 'standard'] as const) : 'basic';
					break;
				}
			}
			if (next === null) break;
			if (comeback && rand() < 0.3) plan = pick(rand, PLANS);
			t = next;
		}
	}

	// Shuffle, then number: payment ids say nothing about time.
	for (let i = pays.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[pays[i], pays[j]] = [pays[j], pays[i]];
	}
	const rows = pays.map((p, i) => `(${9000 + i}, ${p})`);
	return [`INSERT INTO subscriptions VALUES\n${subs.join(',\n')};`, ``, `INSERT INTO payments VALUES\n${rows.join(',\n')};`, ``].join('\n');
}

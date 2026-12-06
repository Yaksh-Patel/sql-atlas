// Generated test: a year of sign-ups with trials, monthly renewals, churn, comebacks, plan changes and refunds, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 350 viewers signing up from June 2024 to June 2025, with trials, renewals on the same day each month, cancellations, comebacks, plan changes and refunds: catches 30-day months, sign-up cohorts, netted refunds and per-subscription cohorts at scale.';

const PRICES = { basic: 599, standard: 1099, premium: 1599 } as const;
type Plan = keyof typeof PRICES;
const PLANS = Object.keys(PRICES) as Plan[];
const DAY = 86_400_000;
const END = Date.UTC(2025, 6, 1); // no payments from July 2025 on (a late refund may still appear)

/** The same day of the month, `months` later, moved back to the month's last day if it is shorter. */
function addMonths(t: number, months: number, anchorDay: number): number {
	const d = new Date(t);
	const y = d.getUTCFullYear();
	const m = d.getUTCMonth() + months;
	const lastDay = new Date(Date.UTC(y, m + 1, 0)).getUTCDate();
	return Date.UTC(y, m, Math.min(anchorDay, lastDay), d.getUTCHours(), d.getUTCMinutes(), d.getUTCSeconds());
}

export default function generate(): string {
	const rand = seededRandom(52_2025);
	const subs: string[] = [];
	const pays: string[] = [];
	let subId = 1000;
	let payId = 50_000;
	const first = Date.UTC(2024, 5, 1);
	const span = Date.UTC(2025, 5, 30) - first;

	const charge = (sub: number, t: number, pence: number) => {
		pays.push(`(${payId++}, ${sub}, '${pgTimestamp(new Date(t))}', ${pence})`);
		if (rand() < 0.04) {
			const back = t + randInt(rand, 1, 6) * DAY + randInt(rand, 0, 86_399) * 1000;
			pays.push(`(${payId++}, ${sub}, '${pgTimestamp(new Date(back))}', ${-pence})`);
		}
	};

	for (let viewer = 1; viewer <= 350; viewer++) {
		let plan: Plan = pick(rand, PLANS);
		let sub = subId++;
		const started = first + Math.floor(rand() * span / 1000) * 1000;
		subs.push(`(${sub}, ${viewer}, '${plan}', '${pgTimestamp(new Date(started))}')`);
		if (rand() < 0.1) continue; // cancelled during the trial: never paid
		let t = started + pick(rand, [0, 7, 14, 14, 30]) * DAY;
		let anchor = new Date(t).getUTCDate();
		while (t < END) {
			charge(sub, t, PRICES[plan]);
			const r = rand();
			if (r < 0.1) {
				// Cancels; some come back one to four months later on a new subscription, paying at once.
				if (rand() >= 0.35) break;
				t = addMonths(t, randInt(rand, 2, 5), anchor) + randInt(rand, -5, 5) * DAY;
				if (t >= END) break;
				plan = pick(rand, PLANS);
				sub = subId++;
				subs.push(`(${sub}, ${viewer}, '${plan}', '${pgTimestamp(new Date(t))}')`);
				anchor = new Date(t).getUTCDate();
			} else if (r < 0.15) {
				// Changes plan at the next renewal: a new subscription from that day.
				t = addMonths(t, 1, anchor);
				if (t >= END) break;
				plan = pick(rand, PLANS.filter((p) => p !== plan));
				sub = subId++;
				subs.push(`(${sub}, ${viewer}, '${plan}', '${pgTimestamp(new Date(t))}')`);
			} else {
				t = addMonths(t, 1, anchor);
			}
		}
	}
	return `INSERT INTO subscriptions VALUES\n${subs.join(',\n')};\nINSERT INTO payments VALUES\n${pays.join(',\n')};\n`;
}

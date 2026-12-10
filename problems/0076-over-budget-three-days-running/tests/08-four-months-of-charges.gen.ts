// Generated test: four months of ad charges for 30 campaigns (about 10,000 charges), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Four months of charges';
export const checks =
	'Thirty campaigns billed one to five times a day from mid-January to mid-May 2025, with hot and cold spells, days without charges, days on exactly the cap, uncapped campaigns and month ends: catches the wrong grain, gaps not seen and slow approaches.';

const CAMPAIGNS = 30;
const DAYS = 120;
const START = Date.UTC(2025, 0, 15); // 15 January 2025
const DAY = 86_400_000;
const NAMES = ['Spring bulbs', 'Herb kit launch', 'Patio pots', 'Seed swap', 'Fern fortnight', 'Rose care', 'Lawn feed', 'Pond plants'];

export default function generate(): string {
	const rand = seededRandom(76202512);
	const campaigns: string[] = [];
	const charges: string[] = [];
	let nextId = 800001;
	for (let c = 1; c <= CAMPAIGNS; c++) {
		const capCents = c % 10 === 0 ? null : randInt(rand, 40, 400) * 100 + randInt(rand, 0, 99);
		campaigns.push(`(${c}, '${NAMES[c % NAMES.length]}', ${capCents === null ? 'NULL' : (capCents / 100).toFixed(2)})`);
		const base = capCents ?? 20_000;
		let hot = rand() < 0.5;
		for (let d = 0; d < DAYS; d++) {
			// Spells: a hot day tends to follow a hot day, so runs of several days build up.
			hot = hot ? rand() < 0.75 : rand() < 0.3;
			if (rand() < 0.08) continue; // no charges today
			let total: number;
			if (rand() < 0.04) total = base; // exactly the cap
			else if (hot) total = Math.round(base * (1.001 + rand() * 0.3));
			else total = Math.round(base * (0.5 + rand() * 0.499));
			const parts = randInt(rand, 1, 5);
			let left = total;
			for (let p = 0; p < parts; p++) {
				const cents = p === parts - 1 ? left : Math.max(1, Math.round((left / (parts - p)) * (0.6 + rand() * 0.8)));
				left -= cents;
				if (cents <= 0) continue;
				const second = rand() < 0.05 ? (rand() < 0.5 ? 0 : 86_399) : randInt(rand, 0, 86_399);
				const at = new Date(START + d * DAY + second * 1000);
				charges.push(`(${nextId++}, ${c}, '${pgTimestamp(at)}', ${(cents / 100).toFixed(2)})`);
			}
		}
	}
	// Shuffle so charge ids and the physical row order say nothing about time.
	for (let i = charges.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[charges[i], charges[j]] = [charges[j], charges[i]];
	}
	return [
		`INSERT INTO campaigns VALUES\n${campaigns.join(',\n')};`,
		``,
		`INSERT INTO ad_charges VALUES\n${charges.join(',\n')};`,
		``
	].join('\n');
}

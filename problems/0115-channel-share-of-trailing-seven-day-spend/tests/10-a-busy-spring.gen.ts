// Generated test: 30 campaigns in five channels, April to June 2025 (about 1,100 rows), fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A busy spring';
export const checks =
	'30 campaigns in five channels with pauses, from April to the end of June, loaded in shuffled order: catches wrong windows, running totals and campaigns counted more than once at scale.';

const DAY = 86_400_000;
const CHANNELS = ['search', 'social', 'email', 'display', 'video'] as const;
const NAMES = ['Spring bulbs', 'Herb kit launch', 'Rose week', 'Lawn care', 'Patio pots', 'Seed swap'] as const;

export default function generate(): string {
	const rand = seededRandom(115_2026);
	const first = Date.UTC(2025, 3, 1);
	const campaigns: string[] = [];
	const rows: string[] = [];
	for (let id = 1; id <= 30; id++) {
		const channel = id <= 5 ? CHANNELS[id - 1] : pick(rand, CHANNELS);
		campaigns.push(`(${id}, '${pick(rand, NAMES)}', '${channel}')`);
		const busy = 0.15 + rand() * 0.6; // share of days with spend
		const base = randInt(rand, 30, 400);
		for (let d = 0; d < 91; d++) {
			if (rand() > busy) continue;
			const cents = rand() < 0.3 ? base * 100 : Math.round(base * 100 * (0.5 + rand()));
			const date = new Date(first + d * DAY).toISOString().slice(0, 10);
			rows.push(`(${id}, '${date}', ${(cents / 100).toFixed(2)})`);
		}
	}
	// Loaded in no particular order, as backfilled invoices would be.
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO campaigns VALUES\n${campaigns.join(',\n')};\n\nINSERT INTO daily_spend VALUES\n${rows.join(',\n')};\n`;
}

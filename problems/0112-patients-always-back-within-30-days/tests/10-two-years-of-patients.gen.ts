// Generated test: about 350 patients and 2,500 appointments over 2024 and 2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two years of patients';
export const checks =
	'About 350 patients and 2,500 appointments in 2024 and 2025: steady patients with gaps up to 30 days, others with the odd 31-day or longer gap, one-visit patients, same-day pairs, no-shows and cancellations between visits, slots at any hour, and ids that do not follow time: catches any-gap tests, one-visit patients kept, 31 or 29 days, hour-based gaps, id order and patients mixed together at scale.';

const DAY = 86_400_000;
const NOISE = ['no_show', 'cancelled', 'scheduled'] as const;

/** A slot on a given day: usually on the quarter hour in clinic hours, sometimes any minute of the night. */
function slot(rand: () => number, day: number): number {
	if (rand() < 0.12) return day + randInt(rand, 0, 24 * 60 - 1) * 60_000;
	return day + (7 * 60 + randInt(rand, 0, 55) * 15) * 60_000;
}

export default function generate(): string {
	const rand = seededRandom(112_2026);
	const start = Date.UTC(2024, 0, 1);
	const end = Date.UTC(2025, 11, 31);
	const rows: { patient: number; provider: number; status: string; at: number }[] = [];
	for (let patient = 1000; patient < 1350; patient++) {
		const provider = randInt(rand, 100, 124);
		const roll = rand();
		// steady: every gap 0 to 30, often right at 29 or 30; slipping: steady but one gap of 31 or more;
		// irregular: gaps of anything up to 90 days; single: one visit.
		const kind = roll < 0.4 ? 'steady' : roll < 0.65 ? 'slipping' : roll < 0.85 ? 'irregular' : 'single';
		const count = kind === 'single' ? 1 : randInt(rand, 2, 11);
		const slipAt = randInt(rand, 1, count - 1);
		let day = start + randInt(rand, 0, 600) * DAY;
		for (let k = 0; k < count && day <= end; k++) {
			if (k > 0) {
				let gap: number;
				if (kind === 'irregular') gap = randInt(rand, 0, 90);
				else if (kind === 'slipping' && k === slipAt) gap = rand() < 0.5 ? 31 : randInt(rand, 32, 70);
				else gap = rand() < 0.3 ? pick(rand, [0, 29, 30, 30]) : randInt(rand, 1, 30);
				const prev = day;
				day += gap * DAY;
				if (day > end) break;
				// Something that is not a visit, sometimes inside the gap.
				if (gap > 2 && rand() < 0.25) {
					rows.push({ patient, provider, status: pick(rand, NOISE), at: slot(rand, prev + randInt(rand, 1, gap - 1) * DAY) });
				}
			}
			rows.push({ patient, provider, status: 'completed', at: slot(rand, day) });
		}
		// Now and then a booking after the last visit that never became one.
		if (rand() < 0.2) {
			rows.push({ patient, provider, status: pick(rand, NOISE), at: slot(rand, day + randInt(rand, 10, 80) * DAY) });
		}
	}
	// Ids are handed out in a shuffled order (records migrated from older systems), and rows are loaded shuffled too.
	const ids = rows.map((_, i) => 5000 + i);
	for (let i = ids.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[ids[i], ids[j]] = [ids[j], ids[i]];
	}
	const lines = rows.map((r, i) => `(${ids[i]}, ${r.patient}, ${r.provider}, '${r.status}', '${pgTimestamp(new Date(r.at))}')`);
	for (let i = lines.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[lines[i], lines[j]] = [lines[j], lines[i]];
	}
	return `INSERT INTO appointments VALUES\n${lines.join(',\n')};\n`;
}

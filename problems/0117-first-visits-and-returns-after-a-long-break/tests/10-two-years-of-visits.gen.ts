// Generated test: about 500 patients and 4,000 appointments from 2023 to mid-2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Two years of visits';
export const checks =
	'About 500 patients and 4,000 appointments from 2023 to mid-2025: steady patients, long breaks (many of 179 to 181 days), same-day pairs, two dates in one week, no-shows inside breaks, and ids that do not follow time.';

const DAY = 86_400_000;
const NOISE = ['no_show', 'cancelled', 'scheduled'] as const;

const slot = (rand: () => number, day: number) => day + (7 * 60 + randInt(rand, 0, 55) * 15) * 60_000;

export default function generate(): string {
	const rand = seededRandom(117_2025);
	const start = Date.UTC(2023, 0, 9);
	const end = Date.UTC(2025, 5, 15);
	const rows: { patient: number; provider: number; status: string; at: number }[] = [];
	for (let patient = 1000; patient < 1500; patient++) {
		const provider = randInt(rand, 100, 124);
		// About a third of patients join during 2025; the rest have a history.
		let day = rand() < 0.3 ? Date.UTC(2025, 0, 1) + randInt(rand, 0, 100) * DAY : start + randInt(rand, 0, 700) * DAY;
		while (day <= end) {
			rows.push({ patient, provider, status: 'completed', at: slot(rand, day) });
			if (rand() < 0.08) rows.push({ patient, provider: provider + 1, status: 'completed', at: slot(rand, day) });
			const roll = rand();
			const gap =
				roll < 0.12 ? randInt(rand, 1, 4)
				: roll < 0.22 ? pick(rand, [179, 180, 180, 181])
				: roll < 0.32 ? randInt(rand, 182, 420)
				: randInt(rand, 14, 120);
			if (gap > 10 && rand() < 0.2) {
				rows.push({ patient, provider, status: pick(rand, NOISE), at: slot(rand, day + randInt(rand, 1, gap - 1) * DAY) });
			}
			day += gap * DAY;
		}
	}
	const shuffle = <T>(list: T[]) => {
		for (let i = list.length - 1; i > 0; i--) {
			const j = randInt(rand, 0, i);
			[list[i], list[j]] = [list[j], list[i]];
		}
		return list;
	};
	const ids = shuffle(rows.map((_, i) => 5000 + i));
	const lines = rows.map((r, i) => `(${ids[i]}, ${r.patient}, ${r.provider}, '${r.status}', '${pgTimestamp(new Date(r.at))}')`);
	return `INSERT INTO appointments VALUES\n${shuffle(lines).join(',\n')};\n`;
}

// Generated test: a year of leave records for 250 people (about 1,500 absences), from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A year of leave';
export const checks =
	'250 people with leave from November 2024 to February 2026: overlaps, duplicates, back-to-back runs, long parental leave over short absences, and leave across both year ends. Catches double counting, wrong merges, missed clipping and slow approaches.';

const DAY = 86_400_000;
const FROM = Date.UTC(2024, 10, 1); // 1 November 2024
const SPAN = 485; // to about the end of February 2026
const KINDS = ['annual', 'annual', 'annual', 'sick', 'sick', 'unpaid'] as const;
const iso = (ms: number) => new Date(ms).toISOString().slice(0, 10);

export default function generate(): string {
	const rand = seededRandom(93202512);
	const rows: string[] = [];
	let nextId = 1;
	for (let e = 1; e <= 250; e++) {
		const count = randInt(rand, 1, 10);
		let lastStart = FROM + randInt(rand, 0, SPAN) * DAY;
		let lastEnd = lastStart;
		for (let i = 0; i < count; i++) {
			let start: number;
			let length: number;
			let kind: string = pick(rand, KINDS);
			const r = rand();
			if (r < 0.03) {
				kind = 'parental';
				length = randInt(rand, 40, 180);
			} else if (r < 0.75) length = randInt(rand, 1, 5);
			else if (r < 0.95) length = randInt(rand, 6, 15);
			else length = randInt(rand, 16, 40);
			const how = rand();
			if (i > 0 && how < 0.15) start = lastEnd + DAY; // back to back
			else if (i > 0 && how < 0.3) start = lastStart + randInt(rand, 0, Math.max(0, (lastEnd - lastStart) / DAY)) * DAY; // overlapping or inside
			else if (i > 0 && how < 0.35) {
				start = lastStart; // entered twice
				length = (lastEnd - lastStart) / DAY + 1;
			} else start = FROM + randInt(rand, 0, SPAN) * DAY;
			const end = start + (length - 1) * DAY;
			rows.push(`(${nextId++}, ${e}, '${kind}', '${iso(start)}', '${iso(end)}')`);
			lastStart = start;
			lastEnd = end;
		}
	}
	for (let i = rows.length - 1; i > 0; i--) {
		const j = randInt(rand, 0, i);
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO absences VALUES\n${rows.join(',\n')};\n`;
}

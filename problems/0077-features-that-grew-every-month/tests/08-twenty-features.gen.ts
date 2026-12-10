// Generated test: twenty features over July 2024 to September 2025 (about 9,000 uses), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Twenty features';
export const checks =
	'Twenty features with about 9,000 uses by 600 users, including uses before and after the window: steady growers, growers launched in February, curves with a flat month, a dip or an empty month, and heavy users repeating a feature many times. Catches skipped empty months, >= instead of >, counting uses and comparisons across features at scale.';

const FEATURES = [
	'templates', 'backlinks', 'voice_memo', 'web_clipper', 'handwriting', 'ai_summary', 'kanban_view',
	'offline_sync', 'tables', 'ocr_search', 'daily_note', 'quick_capture', 'graph_view', 'reminders',
	'pdf_annotate', 'link_preview', 'focus_mode', 'shared_spaces', 'version_history', 'calendar_sync'
];

const DAY = 86_400_000;

/** Distinct users per month, January to June 2025, for one kind of curve. */
function curve(rand: () => number, kind: number): number[] {
	const c: number[] = [];
	let n = kind === 1 ? 0 : randInt(rand, 1, 12);
	for (let m = 0; m < 6; m++) {
		c.push(n);
		n += randInt(rand, 1, 9);
	}
	if (kind === 2) {
		const m = randInt(rand, 1, 5);
		c[m] = c[m - 1]; // a flat month
	}
	if (kind === 3) c[randInt(rand, 1, 4)] = 0; // an empty month
	if (kind === 4) {
		const m = randInt(rand, 1, 5);
		c[m] = Math.max(0, c[m - 1] - randInt(rand, 1, 3)); // a dip
	}
	return c;
}

export default function generate(): string {
	const rand = seededRandom(77062025);
	const rows: string[] = [];
	const add = (user: number, feature: string, t: number) => rows.push(`${user}|${feature}|${pgTimestamp(new Date(t))}`);
	FEATURES.forEach((feature, i) => {
		// Kinds: 0 grows from January, 1 grows from 0 in January, 2 flat month, 3 empty month, 4 dip.
		const kind = i % 5;
		const counts = curve(rand, kind);
		// Heavy users: on a third of the features, a few users repeat it many times, most in early months.
		const heavy = i % 3 === 0;
		counts.forEach((n, m) => {
			const monthStart = Date.UTC(2025, m, 1);
			const days = new Date(Date.UTC(2025, m + 1, 0)).getUTCDate();
			const users = new Set<number>();
			while (users.size < n) users.add(randInt(rand, 1, 600));
			for (const u of users) {
				const uses = heavy && rand() < 0.3 ? randInt(rand, 2, 12 - 2 * m) : randInt(rand, 1, 2);
				for (let k = 0; k < uses; k++) {
					// A few uses fall exactly on the month's first or last second.
					const r = rand();
					const t = r < 0.02 ? monthStart : r < 0.04 ? monthStart + days * DAY - 1000 : monthStart + randInt(rand, 0, days * 86_400 - 1) * 1000;
					add(u, feature, t);
				}
			}
		});
		// Uses outside the window: second half of 2024 and July to September 2025.
		const outside = randInt(rand, 20, 120);
		for (let k = 0; k < outside; k++) {
			const before = rand() < 0.5;
			const t = before
				? Date.UTC(2024, 6, 1) + randInt(rand, 0, 184 * 86_400 - 1) * 1000
				: Date.UTC(2025, 6, 1) + randInt(rand, 0, 92 * 86_400 - 1) * 1000;
			add(randInt(rand, 1, 600), feature, t);
		}
	});
	// Event ids are handed out in no particular order relative to time.
	const ids = rows.map((_, k) => k + 1);
	for (let k = ids.length - 1; k > 0; k--) {
		const j = randInt(rand, 0, k);
		[ids[k], ids[j]] = [ids[j], ids[k]];
	}
	const values = rows.map((r, k) => {
		const [user, feature, at] = r.split('|');
		return `(${ids[k]}, ${user}, '${feature}', '${at}')`;
	});
	return `INSERT INTO feature_uses VALUES\n${values.join(',\n')};\n`;
}

// Generated test: twelve communities and about 2,500 reports from April to the start of October 2025, from a fixed seed,
// plus three fixed communities whose shares differ only after rounding.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'About 2,900 reports across fifteen communities, with open reports young and old, slow resolutions, reports outside the quarter and communities with too few reports: catches wrong shares, NULL handling and filters at scale. Rounding is only for show: 188 of 209 (89.95%) shows as 90.0 but is below 90%, so that community is out; 149 of 164 and 10 of 11 both show 90.9, so they are ordered by community_id, not by the exact share.';

const NAMES = ['Allotment Growers', 'Sourdough Circle', 'Knit & Natter', 'Balcony Herbs', 'Jam & Chutney', 'Pressed Flowers', 'Woodturning Corner', 'Bonsai Beginners', 'Seed Swappers', 'Quilting Bee', 'Pickling Pantry', 'Cacti Collectors'];
const REASONS = ['spam', 'spam', 'abuse', 'off_topic', 'other'];
const HOUR = 3_600_000;

export default function generate(): string {
	const rand = seededRandom(62122026);
	const start = Date.UTC(2025, 3, 1); // 1 April
	const span = Date.UTC(2025, 9, 2) - start; // up to the cut-off, 2 October 00:00
	const cutoff = Date.UTC(2025, 9, 2);
	const lastDays = Date.UTC(2025, 8, 29); // 29 September: an open report from here on is at most 72 hours old at the cut-off
	const communities: string[] = [];
	const reports: string[] = [];
	let id = 920001;
	for (let c = 0; c < NAMES.length; c++) {
		const cid = 201 + c;
		communities.push(`(${cid}, '${NAMES[c]}', '${pgTimestamp(new Date(Date.UTC(2023, 1, 1) + c * 47 * 86_400_000))}')`);
		// Each community has its own habits: how often moderators are quick, and how often a report is forgotten.
		const quickRate = c % 3 === 0 ? 0.97 : c % 3 === 1 ? 0.93 : 0.82;
		const forgetRate = c % 4 === 0 ? 0 : 0.004;
		const n = c === 10 ? 9 : c === 11 ? 4 : randInt(rand, 150, 360);
		for (let k = 0; k < n; k++) {
			const at = start + Math.floor(rand() * span / 1000) * 1000;
			let resolved: number | null;
			const r = rand();
			if (r < forgetRate) resolved = null; // never handled
			else if (at >= lastDays && rand() < 0.3) resolved = null; // made in the last days, not handled yet
			else if (r < forgetRate + 0.002) resolved = at + randInt(rand, 73, 200) * HOUR; // very slow
			else if (rand() < quickRate) resolved = rand() < 0.03 ? at + 24 * HOUR : at + randInt(rand, 300, 86_399) * 1000;
			else resolved = at + randInt(rand, 86_401, 70 * 3_600) * 1000;
			if (resolved !== null && resolved > cutoff) resolved = null; // not handled yet at the cut-off
			const res = resolved === null ? 'NULL' : `'${pgTimestamp(new Date(resolved))}'`;
			const post = 600001 + randInt(rand, 0, 20_000);
			const by = 4001 + randInt(rand, 0, 3_000);
			reports.push(`(${id++}, ${cid}, ${post}, ${by}, '${REASONS[randInt(rand, 0, REASONS.length - 1)]}', '${pgTimestamp(new Date(at))}', ${res})`);
		}
	}
	// Three fixed communities where only the rounding differs: 149 of 164 (90.85%) and 10 of 11 (90.91%)
	// both show 90.9, and 188 of 209 (89.95%) shows 90.0 but is below 90%. Quick reports are
	// resolved in an hour, the rest in 30 hours.
	const ROUNDING: [number, string, number, number, number, number][] = [
		// community_id, name, first report, hours between reports, reports, quick ones
		[213, 'Hedgerow Foragers', Date.UTC(2025, 6, 2, 8), 6, 164, 149],
		[214, 'Dry Stone Wallers', Date.UTC(2025, 7, 1, 10), 24, 11, 10],
		[215, 'Canal Boat Life', Date.UTC(2025, 6, 1, 12), 6, 209, 188]
	];
	for (const [cid, label, first, every, n, quick] of ROUNDING) {
		communities.push(`(${cid}, '${label}', '${pgTimestamp(new Date(Date.UTC(2024, cid - 213 + 1, 1, 9)))}')`);
		for (let g = 1; g <= n; g++) {
			const at = first + g * every * HOUR;
			const resolved = at + (g <= quick ? 1 : 30) * HOUR;
			reports.push(`(${id++}, ${cid}, ${620000 + g}, ${4001 + g}, 'spam', '${pgTimestamp(new Date(at))}', '${pgTimestamp(new Date(resolved))}')`);
		}
	}
	return `INSERT INTO communities VALUES\n${communities.join(',\n')};\n\nINSERT INTO reports VALUES\n${reports.join(',\n')};\n`;
}

// Generated test: about 1,400 pickups around March 2025 and March 2024, from a fixed seed.
import { pick, pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A busy spring';
export const checks =
	'About 1,400 shipments picked up from mid-February to mid-April 2025 plus March 2024, with shuffled ids, pickups at midnight and late on 31 March, same-second pickups and NULL statuses: catches every filter and ordering mistake at scale.';

const MIN = 60_000;
const SERVICES = ['standard', 'standard', 'standard', 'express', 'next_day'] as const;
const OPEN = ['in_transit', 'in_transit', 'held_at_depot', 'out_for_delivery'] as const;

export default function generate(): string {
	const rand = seededRandom(98032025);
	const ids: number[] = [];
	for (let k = 0; k < 1400; k++) ids.push(54000 + k * 4 + randInt(rand, 0, 3));
	for (let k = ids.length - 1; k > 0; k--) {
		const j = randInt(rand, 0, k);
		[ids[k], ids[j]] = [ids[j], ids[k]];
	}
	const now = Date.UTC(2025, 3, 15, 8, 0, 0); // the table is read on 15 April 2025
	const rows: string[] = [];
	let next = 0;
	const add = (from: number, days: number, count: number) => {
		for (let k = 0; k < count; k++) {
			// Whole minutes, so pickups share a time; some land exactly at midnight.
			const at = rand() < 0.04 ? from + randInt(rand, 0, days - 1) * 1440 * MIN : from + randInt(rand, 0, days * 1440 - 1) * MIN;
			const ageDays = (now - at) / (1440 * MIN);
			const r = rand();
			let status: string;
			if (ageDays < 1.5 && r < 0.5) status = 'NULL';
			else if (r < 0.04) status = 'NULL';
			else if (r < Math.max(0.08, 0.9 - ageDays * 0.02)) status = `'${pick(rand, OPEN)}'`;
			else status = `'delivered'`;
			rows.push(`(${ids[next++]}, ${randInt(rand, 1, 8)}, '${pick(rand, SERVICES)}', '${pgTimestamp(new Date(at))}', ${status})`);
		}
	};
	add(Date.UTC(2025, 1, 15), 59, 1150); // 15 February to 14 April 2025
	add(Date.UTC(2025, 2, 31, 18), 1, 40); // a late rush on 31 March 2025 (18:00 to 18:00 next day)
	add(Date.UTC(2024, 2, 1), 31, 210); // March 2024
	return `INSERT INTO shipments VALUES\n${rows.join(',\n')};\n`;
}

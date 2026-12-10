// Generated test: a week of scans for 150 parcels (about 600 rows), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A week of scans';
export const checks = 'About 600 scans of 150 parcels, ids given out in upload order rather than scan order, a few same-moment pairs and some parcels scanned once: catches a missing partition and ordering by scan_id at scale.';

type Scan = { parcel: number; location: number; at: number; upload: number };

export default function generate(): string {
	const rand = seededRandom(56202503);
	const start = Date.UTC(2025, 2, 3);
	const scans: Scan[] = [];
	for (let parcel = 706001; parcel <= 706150; parcel++) {
		let at = start + randInt(rand, 0, 5 * 86_400) * 1000;
		const count = rand() < 0.1 ? 1 : randInt(rand, 2, 7);
		for (let k = 0; k < count; k++) {
			if (k > 0) at += rand() < 0.04 ? 0 : randInt(rand, 5 * 60, 3 * 86_400) * 1000;
			// Scanners upload up to 12 hours after the scan.
			scans.push({ parcel, location: randInt(rand, 1, 12), at, upload: at + randInt(rand, 0, 12 * 3600) * 1000 });
		}
	}
	scans.sort((a, b) => a.upload - b.upload || a.parcel - b.parcel);
	const rows = scans.map((s, i) => `(${i + 1}, ${s.parcel}, ${s.location}, '${pgTimestamp(new Date(s.at))}')`);
	return `INSERT INTO parcel_scans VALUES\n${rows.join(',\n')};\n`;
}

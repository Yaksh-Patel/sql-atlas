// Generated test: a month of shipments from eight depots (about 900 rows), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger network';
export const checks = 'About 900 shipments with 0 to 4 parcels each, some unweighed or without a fragile flag, and one depot with no shipments: catches fan-out and dropped empty shipments at scale.';

const DEPOTS = ['Northgate', 'Harbourside', 'Fenwick Road', 'Millbrook', 'Castle Quay', 'Ashby Cross', 'Wrenfield', 'Old Mill Lane'];
const SERVICES = ['standard', 'standard', 'express', 'next_day'] as const;

export default function generate(): string {
	const rand = seededRandom(42042025);
	const start = Date.UTC(2025, 2, 1);
	const depots = DEPOTS.map((name, i) => `(${i + 1}, '${name}')`);
	const rows: string[] = [];
	for (let id = 50001; id <= 50900; id++) {
		// Depot 8 has no shipments this month; depot 7 is small.
		const depot = rand() < 0.03 ? 7 : randInt(rand, 1, 6);
		const at = pgTimestamp(new Date(start + randInt(rand, 0, 31 * 86_400 - 1) * 1000));
		const parcels: string[] = [];
		for (let k = rand() < 0.1 ? 0 : randInt(rand, 1, 4); k > 0; k--) {
			const parts: string[] = [];
			if (rand() < 0.92) parts.push(`"weight_kg": ${(randInt(rand, 10, 3000) / 100).toString()}`);
			const f = rand();
			if (f < 0.8) parts.push(`"fragile": ${f < 0.2}`);
			parcels.push(`{${parts.join(', ')}}`);
		}
		rows.push(`(${id}, ${depot}, '${SERVICES[randInt(rand, 0, 3)]}', '${at}', '[${parcels.join(', ')}]')`);
	}
	return `INSERT INTO depots VALUES\n${depots.join(',\n')};\nINSERT INTO shipments VALUES\n${rows.join(',\n')};\n`;
}

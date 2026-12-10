// Generated test: one morning's queue at all eight depots (about 400 parcels), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A busy morning';
export const checks =
	'About 400 parcels queued at eight depots between 05:00 and 07:00, on whole minutes so many share a queue time, with parcel ids in no relation to the queue and light parcels behind heavy ones: catches the wrong order, the RANGE frame on ties, a missing PARTITION BY and skipping ahead at scale.';

export default function generate(): string {
	const rand = seededRandom(68031425);
	const start = Date.UTC(2025, 2, 24, 5, 0, 0);
	// Hand out parcel ids from a shuffled pool, so id order says nothing about queue order.
	const ids: number[] = [];
	for (let k = 0; k < 600; k++) ids.push(700000 + k * 3 + randInt(rand, 0, 2));
	for (let k = ids.length - 1; k > 0; k--) {
		const j = randInt(rand, 0, k);
		[ids[k], ids[j]] = [ids[j], ids[k]];
	}
	const rows: string[] = [];
	let next = 0;
	for (let depot = 1; depot <= 8; depot++) {
		const size = randInt(rand, 25, 75);
		for (let k = 0; k < size; k++) {
			const at = pgTimestamp(new Date(start + randInt(rand, 0, 120) * 60_000));
			// Mostly 5 to 30 kg, with a share of light parcels (envelopes and small boxes).
			const cents = rand() < 0.3 ? randInt(rand, 10, 300) : randInt(rand, 500, 3000);
			rows.push(`(${ids[next++]}, ${depot}, '${at}', ${(cents / 100).toFixed(2)})`);
		}
	}
	return `INSERT INTO loading_queue VALUES\n${rows.join(',\n')};\n`;
}

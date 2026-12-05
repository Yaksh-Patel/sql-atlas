// Generated test: three months of shipments from eight depots (about 2,500 rows), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'February to April for eight depots of very different sizes and punctuality, with parcels in transit: catches wrong weighting, wrong grain and joins that multiply rows.';

const DEPOTS = ['Northgate', 'Harbourside', 'Fenwick Road', 'Millbrook', 'Castle Quay', 'Ashby Cross', 'Wrenfield', 'Old Mill Lane'];

export default function generate(): string {
	const rand = seededRandom(20261206);
	const first = Date.UTC(2024, 1, 1); // 1 February 2024
	const rows: string[] = [];
	let id = 50000;
	DEPOTS.forEach((_, i) => {
		const depot = i + 1;
		if (depot === 8) return; // Old Mill Lane ships nothing in this period
		const volume = randInt(rand, 20, 700);
		const punctual = 0.55 + rand() * 0.43; // this depot's chance of delivering on or before the promise
		for (let k = 0; k < volume; k++) {
			const day = randInt(rand, 0, 89); // promised dates from 1 Feb to 30 Apr
			const promised = new Date(first + day * 86_400_000);
			const promisedText = promised.toISOString().slice(0, 10);
			let delivered = 'NULL';
			if (rand() >= 0.07) {
				const offset = rand() < punctual ? -randInt(rand, 0, 2) : randInt(rand, 1, 5);
				const t = new Date(promised.getTime() + offset * 86_400_000 + randInt(rand, 7 * 3600, 22 * 3600) * 1000);
				delivered = `'${pgTimestamp(t)}'`;
			}
			rows.push(`(${id++}, ${depot}, '${promisedText}', ${delivered})`);
		}
	});
	const depots = DEPOTS.map((name, i) => `(${i + 1}, '${name}')`).join(',\n    ');
	return `INSERT INTO depots VALUES\n    ${depots};\nINSERT INTO shipments VALUES\n${rows.join(',\n')};\n`;
}

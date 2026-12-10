// Generated test: a year of cheques on 40 accounts (about 3,000 rows), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A year of cheques';
export const checks =
	'About 3,000 cheques on 40 accounts whose number ranges often overlap, with missing runs of 1 to 12 numbers, repeats from double loads and unreadable numbers: catches a missing PARTITION BY, repeats treated as gaps and off-by-one ends at scale.';

export default function generate(): string {
	const rand = seededRandom(71122026);
	const start = Date.UTC(2025, 0, 1);
	const rows: string[] = [];
	let id = 830001;
	for (let account = 5101; account <= 5140; account++) {
		// a few shared number ranges, so accounts' chequebooks overlap
		let n = 100000 * randInt(rand, 1, 4) + randInt(rand, 0, 30) * 25;
		const count = randInt(rand, 20, 120);
		for (let k = 0; k < count; k++) {
			const when = pgTimestamp(new Date(start + randInt(rand, 0, 364 * 86_400) * 1000));
			const amount = (randInt(rand, 500, 250000) / 100).toFixed(2);
			const unreadable = rand() < 0.03;
			rows.push(`(${id++}, ${account}, ${unreadable ? 'NULL' : n}, ${amount}, '${when}')`);
			if (!unreadable && rand() < 0.06) rows.push(`(${id++}, ${account}, ${n}, ${amount}, '${when}')`);
			n += rand() < 0.12 ? randInt(rand, 2, 13) : 1;
		}
	}
	for (let i = rows.length - 1; i > 0; i--) {
		const j = Math.floor(rand() * (i + 1));
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	return `INSERT INTO cheques VALUES\n${rows.join(',\n')};\n`;
}

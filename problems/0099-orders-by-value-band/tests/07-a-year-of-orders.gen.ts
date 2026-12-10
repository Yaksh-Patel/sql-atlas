// Generated test: 2,000 orders from a fixed seed, with amounts from 2.50 to 900.00 and some exactly on a band edge.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A year of orders';
export const checks =
	'2,000 orders over 2025, mostly under 150 with a long tail up to 900.00, about one in ten exactly on a band edge and some a few pence under one: catches edges counted twice or in the wrong band, rounding to whole pounds and a top band that stops at 225.';

const START = Date.UTC(2025, 0, 1);
const YEAR = 365 * 86_400_000;

export default function generate(): string {
	const rand = seededRandom(99_2025);
	const rows: string[] = [];
	for (let i = 0; i < 2000; i++) {
		let pence: number;
		const r = rand();
		if (r < 0.1) pence = randInt(rand, 1, 8) * 2500; // exactly on an edge, 25.00 to 200.00
		else if (r < 0.18) pence = randInt(rand, 1, 8) * 2500 - randInt(rand, 1, 60); // a few pence under an edge
		else if (r < 0.8) pence = randInt(rand, 250, 15000);
		else if (r < 0.93) pence = randInt(rand, 15000, 30000);
		else pence = randInt(rand, 30000, 90000);
		const at = START + Math.floor((rand() * YEAR) / 60_000) * 60_000;
		rows.push(`(${1000 + i}, ${randInt(rand, 1, 400)}, ${(pence / 100).toFixed(2)}, '${pgTimestamp(new Date(at))}')`);
	}
	return `INSERT INTO orders VALUES\n${rows.join(',\n')};\n`;
}

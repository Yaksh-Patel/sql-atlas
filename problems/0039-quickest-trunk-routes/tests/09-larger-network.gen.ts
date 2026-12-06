// Generated test: a random trunk network over all 12 depots and hubs (32 one-way links), from a fixed seed.
import { randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger network';
export const checks = 'A random network of 12 depots and 32 one-way links with many loops and tied hours: catches wrong tie-breaks, missing loop checks and slow approaches.';

export default function generate(): string {
	const rand = seededRandom(20261206);
	const seen = new Set<string>();
	const rows: string[] = [];
	while (rows.length < 32) {
		const from = randInt(rand, 1, 12);
		const to = randInt(rand, 1, 12);
		const key = `${from}-${to}`;
		if (from === to || seen.has(key)) continue;
		seen.add(key);
		const hours = (randInt(rand, 1, 16) / 2).toFixed(1); // 0.5 to 8.0 in half hours, so ties are common
		rows.push(`(${from}, ${to}, ${hours})`);
	}
	return `INSERT INTO trunk_links VALUES\n${rows.join(',\n')};\n`;
}

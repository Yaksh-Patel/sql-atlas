// Generated test: two weeks of Fieldnote events (about 1,600 rows), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'About 1,600 events with every kind of latency (numbers, JSON strings, JSON null, missing) and other event types mixed in: catches text comparison and miscounted timed searches at scale.';

const SOURCES = ['toolbar', 'command_bar', 'quick_open'] as const;
const PLATFORMS = ['web', 'ios', 'android'] as const;

export default function generate(): string {
	const rand = seededRandom(41052024);
	const start = Date.UTC(2024, 4, 1);
	const rows: string[] = [];
	for (let id = 1; id <= 1600; id++) {
		const user = randInt(rand, 1, 300);
		const platform = pick(rand, PLATFORMS);
		const at = pgTimestamp(new Date(start + randInt(rand, 0, 14 * 86_400 - 1) * 1000));
		const r = rand();
		let type: string;
		let props: string;
		if (r < 0.12) {
			type = 'app_open';
			props = `{"coldStart": ${rand() < 0.3}, "latencyMs": ${randInt(rand, 300, 4000)}}`;
		} else if (r < 0.22) {
			type = 'note_create';
			props = `{"words": ${randInt(rand, 0, 900)}}`;
		} else {
			type = 'search';
			// Mostly fast, with a long tail: 20 ms to about 8 s.
			const ms = Math.round(20 * Math.pow(400, rand() ** 1.6));
			const k = rand();
			let latency: string;
			if (k < 0.08) latency = '';
			else if (k < 0.13) latency = '"latencyMs": null, ';
			else if (platform === 'web' && k < 0.3) latency = `"latencyMs": "${ms}", `;
			else latency = `"latencyMs": ${ms}, `;
			props = `{"source": "${pick(rand, SOURCES)}", ${latency}"resultCount": ${randInt(rand, 0, 20)}}`;
		}
		rows.push(`(${id}, ${user}, '${type}', '${platform}', '${at}', '${props}')`);
	}
	return `INSERT INTO events VALUES\n${rows.join(',\n')};\n`;
}

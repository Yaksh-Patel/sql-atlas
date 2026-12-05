// Generated test: a quarter of activity for 30 users (about 2,000 events), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Three months of activity for 30 users: catches wrong grain, joins that multiply rows, and slow approaches.';

const TYPES = ['app_open', 'note_create', 'note_edit', 'note_share', 'search'] as const;
const PLATFORMS = ['web', 'ios', 'android'] as const;

export default function generate(): string {
	const rand = seededRandom(20241205);
	const start = Date.UTC(2024, 0, 1);
	const rows: string[] = [];
	let id = 1;
	for (let user = 1; user <= 30; user++) {
		const stay = 0.55 + rand() * 0.4; // chance of staying active the next day
		const begin = 0.15 + rand() * 0.3; // chance of becoming active after a quiet day
		let active = false;
		for (let day = 0; day < 91; day++) {
			active = rand() < (active ? stay : begin);
			if (!active) continue;
			for (let k = randInt(rand, 1, 3); k > 0; k--) {
				const t = new Date(start + day * 86_400_000 + randInt(rand, 0, 86_399) * 1000);
				rows.push(`(${id++}, ${user}, '${pick(rand, TYPES)}', '${pick(rand, PLATFORMS)}', '${pgTimestamp(t)}')`);
			}
		}
	}
	return `INSERT INTO events VALUES\n${rows.join(',\n')};\n`;
}

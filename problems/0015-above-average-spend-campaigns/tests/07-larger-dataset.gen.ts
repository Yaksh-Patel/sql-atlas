// Generated test: 300 campaigns over 2024-2026 with some unbilled, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Three hundred campaigns across three years, some not billed yet and some on the year boundaries.';

const CHANNELS = ['search', 'social', 'email', 'display', 'video'] as const;
const NAMES = ['Spring bulbs', 'Herb kit launch', 'Patio pots sale', 'Seed swap newsletter', 'Houseplant care tips', 'Summer sale', 'Autumn bulbs', 'Holiday wreaths'] as const;
const EDGES = ['2024-12-31', '2025-01-01', '2025-12-31', '2026-01-01'];

export default function generate(): string {
	const rand = seededRandom(20251231);
	const start = Date.UTC(2024, 0, 1);
	const rows: string[] = [];
	for (let id = 1; id <= 300; id++) {
		const date = rand() < 0.06 ? pick(rand, EDGES) : new Date(start + randInt(rand, 0, 1095) * 86_400_000).toISOString().slice(0, 10);
		const spend = rand() < 0.1 ? 'NULL' : (randInt(rand, 5_000, 2_000_000) / 100).toFixed(2);
		rows.push(`(${id}, '${pick(rand, NAMES)}', '${pick(rand, CHANNELS)}', '${date}', ${spend})`);
	}
	return `INSERT INTO campaigns VALUES\n${rows.join(',\n')};\n`;
}

// Generated test: 40 campaigns and about 3,000 clicks, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Forty campaigns and about 3,000 clicks, including campaigns with no clicks and campaigns clicked only by bots.';

const CHANNELS = ['search', 'social', 'email', 'display', 'video'] as const;
const NAMES = ['Spring bulbs', 'Herb kit launch', 'Patio pots sale', 'Seed swap newsletter', 'Houseplant care tips', 'Rose pruning guide', 'Bird feeder bundle', 'Pond plants'] as const;

export default function generate(): string {
	const rand = seededRandom(1206);
	const start = Date.UTC(2024, 0, 1);
	const campaigns: string[] = [];
	const clicks: string[] = [];
	let clickId = 10000;
	for (let id = 1; id <= 40; id++) {
		const day = randInt(rand, 0, 600);
		const begin = new Date(start + day * 86_400_000);
		campaigns.push(`(${id}, '${pick(rand, NAMES)}', '${pick(rand, CHANNELS)}', '${begin.toISOString().slice(0, 10)}')`);
		const kind = rand();
		if (kind < 0.12) continue; // never clicked
		const botShare = kind < 0.24 ? 1 : rand() * 0.3; // some campaigns are clicked only by bots
		for (let k = randInt(rand, 1, 140); k > 0; k--) {
			const t = new Date(begin.getTime() + randInt(rand, 0, 30 * 86_400 - 1) * 1000);
			clicks.push(`(${clickId++}, ${id}, '${pgTimestamp(t)}', ${rand() < botShare})`);
		}
	}
	return `INSERT INTO campaigns VALUES\n${campaigns.join(',\n')};\n\nINSERT INTO clicks VALUES\n${clicks.join(',\n')};\n`;
}

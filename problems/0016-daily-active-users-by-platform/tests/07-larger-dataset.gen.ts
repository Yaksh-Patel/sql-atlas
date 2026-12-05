// Generated test: three weeks of activity for 150 users (a few thousand events), from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Three weeks of activity for 150 users around the window: catches wrong grain, counting events, and the window boundaries at scale.';

const PLATFORMS = ['web', 'ios', 'android'] as const;

export default function generate(): string {
	const rand = seededRandom(20241206);
	const start = Date.UTC(2024, 5, 3); // 3 June 2024, a week before the window
	const rows: string[] = [];
	let id = 1;
	for (let user = 1; user <= 150; user++) {
		const activity = 0.2 + rand() * 0.6; // chance of being active on a given day
		const home = pick(rand, PLATFORMS);
		for (let day = 0; day < 21; day++) {
			if (rand() >= activity) continue;
			// Mostly the user's usual platform, sometimes a second one the same day.
			const platforms = rand() < 0.25 ? [home, pick(rand, PLATFORMS)] : [home];
			for (const platform of platforms) {
				for (let k = randInt(rand, 1, 4); k > 0; k--) {
					const t = new Date(start + day * 86_400_000 + randInt(rand, 0, 86_399) * 1000);
					rows.push(`(${id++}, ${user}, '${platform}', '${pgTimestamp(t)}')`);
				}
			}
		}
	}
	return `INSERT INTO events VALUES\n${rows.join(',\n')};\n`;
}

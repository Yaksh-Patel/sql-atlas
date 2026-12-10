// Generated test: a year of checklist events for 1,500 new members, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A year of new members';
export const checks = 'About 1,500 members and 9,000 events in 2024: steps done in and out of order, repeated completions, dismissals before and after completing, two retired steps and one current step that only ever gets dismissed. Catches counting events, counting dismissals and losing or adding steps at scale.';

const STEPS = [
	'Add a profile photo',
	'Pick your hobbies',
	'Join a community',
	'Follow three members',
	'Like a post',
	'Write your first post',
	'Reply to someone',
	'Invite a friend'
];
const MINUTE = 60_000;

export default function generate(): string {
	const rand = seededRandom(85102026);
	const steps = STEPS.map((s, i) => `(${i + 1}, '${s}')`);
	const rows: string[] = [];
	let id = 1410001;
	const log = (user: number, step: number, action: string, at: number) => {
		rows.push(`(${id++}, ${user}, ${step}, '${action}', '${pgTimestamp(new Date(at))}')`);
	};
	for (let u = 4001; u <= 5500; u++) {
		let at = Date.UTC(2024, 0, 1) + randInt(rand, 0, 360 * 24 * 60) * MINUTE;
		// Retired steps 9 and 10 from before they were taken off the list.
		if (rand() < 0.15) log(u, rand() < 0.5 ? 9 : 10, rand() < 0.8 ? 'completed' : 'dismissed', at - randInt(rand, 1, 60) * MINUTE);
		// Each member works down the list and stops at some point; step 8 is only ever dismissed.
		let keepGoing = 0.85;
		for (let step = 1; step <= 8; step++) {
			if (rand() > keepGoing) break;
			keepGoing *= 0.9;
			at += randInt(rand, 1, 600) * MINUTE;
			// Sometimes the member does a later step first.
			const s = step < 7 && rand() < 0.1 ? step + 1 : step;
			if (s === 8 || rand() < 0.12) {
				log(u, s, 'dismissed', at);
				if (s !== 8 && rand() < 0.3) log(u, s, 'completed', at + randInt(rand, 60, 20_000) * MINUTE);
				continue;
			}
			log(u, s, 'completed', at);
			// Redo the step later (a new photo, another community), sometimes several times.
			while (rand() < 0.3) log(u, s, 'completed', at + randInt(rand, 1, 40_000) * MINUTE);
			if (rand() < 0.05) log(u, s, 'dismissed', at + randInt(rand, 1, 40_000) * MINUTE);
		}
	}
	return `INSERT INTO onboarding_steps VALUES\n${steps.join(',\n')};\n` + `INSERT INTO checklist_events VALUES\n${rows.join(',\n')};\n`;
}

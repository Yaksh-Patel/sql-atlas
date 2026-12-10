// Generated test: a month of the upgrade-page experiment for 1,200 users, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A month of the experiment';
export const checks = 'About 1,200 users seen one to five times each, a few in both variants, purchases before, at and after the first exposure, repeat purchases, and a second experiment running alongside: catches counting rows, mixed users, purchase timing and rounding at scale.';

const MINUTE = 60_000;
const NOISE = ['app_open', 'note_create', 'note_edit', 'search', 'upgrade_view'];

export default function generate(): string {
	const rand = seededRandom(95122026);
	const start = Date.UTC(2025, 5, 2); // 2 June 2025
	const exposures: string[] = [];
	const events: string[] = [];
	let exposureId = 1;
	let eventId = 1;
	const expose = (user: number, experiment: string, variant: string, at: number) =>
		exposures.push(`(${exposureId++}, ${user}, '${experiment}', '${variant}', '${pgTimestamp(new Date(at))}')`);
	const event = (user: number, type: string, at: number) =>
		events.push(`(${eventId++}, ${user}, '${type}', '${pgTimestamp(new Date(at))}')`);

	for (let user = 1; user <= 1200; user++) {
		// About a fifth of the users are only in the other experiment.
		if (rand() < 0.2) {
			expose(user, 'search_bar_redesign', rand() < 0.5 ? 'control' : 'command_bar', start + randInt(rand, 0, 28 * 24 * 60) * MINUTE);
			if (rand() < 0.15) event(user, 'upgrade_purchase', start + randInt(rand, 0, 30 * 24 * 60) * MINUTE);
			continue;
		}
		const variant = rand() < 0.5 ? 'control' : 'annual_first';
		const other = variant === 'control' ? 'annual_first' : 'control';
		const first = start + randInt(rand, 0, 28 * 24 * 60) * MINUTE + randInt(rand, 0, 59) * 1000;
		let at = first;
		const seen = randInt(rand, 1, 5);
		for (let i = 0; i < seen; i++) {
			// Now and then a user also gets the other page (the web client bug): about 2% of users end up in both.
			const v = i > 0 && rand() < 0.01 ? other : variant;
			expose(user, 'upgrade_page_annual', v, at);
			at += randInt(rand, 1, 4 * 24 * 60) * MINUTE;
		}
		if (rand() < 0.3) expose(user, 'search_bar_redesign', rand() < 0.5 ? 'control' : 'command_bar', start + randInt(rand, 0, 28 * 24 * 60) * MINUTE);
		// annual_first converts a little better than control.
		const r = rand();
		const afterRate = variant === 'annual_first' ? 0.17 : 0.12;
		if (r < 0.06) {
			// Bought before seeing the experiment (some a second before, some the same second after).
			event(user, 'upgrade_purchase', first - (rand() < 0.2 ? 1000 : randInt(rand, 1, 60 * 24 * 60) * MINUTE));
			if (rand() < 0.3) event(user, 'upgrade_purchase', first + randInt(rand, 0, 20 * 24 * 60) * MINUTE);
		} else if (r < 0.06 + afterRate) {
			event(user, 'upgrade_purchase', rand() < 0.1 ? first : first + randInt(rand, 1, 40 * 24 * 60) * MINUTE);
			if (rand() < 0.2) event(user, 'upgrade_purchase', first + randInt(rand, 40 * 24 * 60, 90 * 24 * 60) * MINUTE);
		}
		const noise = randInt(rand, 0, 2);
		for (let i = 0; i < noise; i++) event(user, NOISE[randInt(rand, 0, NOISE.length - 1)], first + randInt(rand, -5 * 24 * 60, 20 * 24 * 60) * MINUTE);
	}
	return (
		`INSERT INTO experiment_exposures VALUES\n${exposures.join(',\n')};\n` +
		`INSERT INTO events VALUES\n${events.join(',\n')};\n`
	);
}

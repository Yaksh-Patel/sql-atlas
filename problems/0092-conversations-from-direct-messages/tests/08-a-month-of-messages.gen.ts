// Generated test: a month of direct messages between 40 pairs of members, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A month of messages';
export const checks = 'About 2,500 messages in November 2025 between 40 pairs drawn from 25 members, interleaved in time: quick back-and-forth, gaps just under, exactly at and just over 60 minutes, and quiet spells of hours or days. Catches direction, boundary, partition and interval mistakes at scale.';

const SECOND = 1000;
const MINUTE = 60 * SECOND;

export default function generate(): string {
	const rand = seededRandom(92102026);
	// 40 different pairs from members 4001-4025.
	const pairs: [number, number][] = [];
	const seen = new Set<string>();
	while (pairs.length < 40) {
		const a = 4001 + randInt(rand, 0, 24);
		const b = 4001 + randInt(rand, 0, 24);
		if (a === b || seen.has(`${Math.min(a, b)}-${Math.max(a, b)}`)) continue;
		seen.add(`${Math.min(a, b)}-${Math.max(a, b)}`);
		pairs.push([a, b]);
	}
	const msgs: { sender: number; recipient: number; at: number }[] = [];
	const start = Date.UTC(2025, 10, 1);
	for (const [a, b] of pairs) {
		let at = start + randInt(rand, 0, 3 * 24 * 60) * MINUTE;
		const n = randInt(rand, 30, 95);
		for (let i = 0; i < n; i++) {
			const r = rand();
			if (i > 0) {
				// Mostly quick replies; sometimes a gap near the hour or a long quiet spell.
				if (r < 0.7) at += randInt(rand, 0, 25 * 60) * SECOND;
				else if (r < 0.78) at += randInt(rand, 40, 58) * MINUTE;
				else if (r < 0.82) at += 59 * MINUTE + 59 * SECOND;
				else if (r < 0.87) at += 60 * MINUTE;
				else if (r < 0.9) at += 60 * MINUTE + SECOND;
				else if (r < 0.96) at += randInt(rand, 2, 20) * 60 * MINUTE;
				else at += randInt(rand, 1, 3) * 24 * 60 * MINUTE + randInt(rand, 0, 59) * MINUTE;
			}
			// Either member may write; runs from one side happen.
			const fromA = rand() < 0.5;
			msgs.push({ sender: fromA ? a : b, recipient: fromA ? b : a, at });
		}
	}
	msgs.sort((x, y) => x.at - y.at);
	let id = 1120001;
	const rows = msgs.map((m) => `(${id++}, ${m.sender}, ${m.recipient}, '${pgTimestamp(new Date(m.at))}')`);
	return `INSERT INTO direct_messages VALUES\n${rows.join(',\n')};\n`;
}

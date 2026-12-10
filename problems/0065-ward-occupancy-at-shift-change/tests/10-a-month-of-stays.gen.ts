// Generated test: a month of stays on seven wards (about 450 stays), from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'A month of stays';
export const checks = 'About 450 stays over April 2025 on seven wards (one never used), many starting or ending exactly at a handover, moves between wards, and patients still on a ward: catches boundary, NULL and empty-shift mistakes at scale (630 rows).';

const WARDS = ['Larch', 'Rowan', 'Hazel', 'Alder', 'Birch', 'Cedar', 'Willow'];
const HOUR = 3_600_000;
const QUARTER = 15 * 60_000;
const HANDOVERS = [7, 15, 23];

/** A time somewhere in [from, from + spanHours]: on a handover a quarter of the time, otherwise on a quarter hour. */
function someTime(rand: () => number, from: number, spanHours: number): number {
	const t = from + randInt(rand, 1, spanHours * 4) * QUARTER;
	if (rand() < 0.25) {
		const day = Math.floor(t / (24 * HOUR)) * 24 * HOUR;
		const h = HANDOVERS[randInt(rand, 0, 2)];
		const onDot = day + h * HOUR;
		return onDot > from ? onDot : onDot + 24 * HOUR;
	}
	return t;
}

export default function generate(): string {
	const rand = seededRandom(65122026);
	const wards = WARDS.map((name, i) => `(${i + 10}, '${name}')`);
	const stays: string[] = [];
	const start = Date.UTC(2025, 2, 22); // 22 March 2025, ten days before the period
	const end = Date.UTC(2025, 4, 1); // 1 May 2025
	let stayId = 30000;
	for (let patient = 3000; stays.length < 450; patient++) {
		let ward = randInt(rand, 10, 15); // Willow (16) is never used
		let admitted = start + randInt(rand, 0, 40 * 24 * 4) * QUARTER;
		// One patient's chain of stays: moves between wards end one stay as the next begins.
		for (;;) {
			const discharged = someTime(rand, admitted, randInt(rand, 4, 240));
			const stillThere = discharged >= end || rand() < 0.04;
			stays.push(
				`(${stayId++}, ${patient}, ${ward}, '${pgTimestamp(new Date(admitted))}', ${stillThere ? 'NULL' : `'${pgTimestamp(new Date(discharged))}'`})`
			);
			if (stillThere || rand() > 0.2) break;
			let next = randInt(rand, 10, 15);
			if (next === ward) next = next === 15 ? 10 : next + 1;
			ward = next;
			admitted = discharged;
		}
	}
	return (
		`INSERT INTO wards VALUES\n${wards.join(',\n')};\n` +
		`INSERT INTO stays VALUES\n${stays.join(',\n')};\n` +
		`INSERT INTO report_period VALUES\n    ('2025-04-01', '2025-04-30');\n`
	);
}

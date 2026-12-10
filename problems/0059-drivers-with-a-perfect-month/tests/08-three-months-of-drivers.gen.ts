// Generated test: 40 drivers and about 1,500 shipments promised from May to July 2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three months of drivers';
export const checks = 'Forty drivers and about 1,500 shipments promised in May, June and July, with careful and careless drivers, hand-overs at midnight, shipments still out and late deliveries across the month ends: catches the wrong month, NULLs not counted as late and late rows filtered out at scale.';

const FIRST = ['Isla', 'Tomasz', 'Priya', 'Callum', 'Hana', 'Ruth', 'Marek', 'Lena', 'Freya', 'Owen', 'Simone', 'Dev'];
const LAST = ['Brennan', 'Webb', 'Okafor', 'Reyes', 'Lindqvist', 'Adeyemi', 'Sowa', 'Holt', 'Castell', 'Varga'];
const SERVICES = ['standard', 'standard', 'express', 'next_day'];

const DAY = 86_400_000;

export default function generate(): string {
	const rand = seededRandom(59062025);
	const may1 = Date.UTC(2025, 4, 1);
	const drivers: string[] = [];
	const rows: string[] = [];
	let id = 50001;
	for (let driver = 100; driver < 140; driver++) {
		drivers.push(`(${driver}, '${pick(rand, FIRST)} ${pick(rand, LAST)}', ${randInt(rand, 1, 8)})`);
		// About 40% of drivers never miss in June; the rest miss now and then.
		const careful = rand() < 0.4;
		const count = randInt(rand, 10, 65);
		for (let k = 0; k < count; k++) {
			const promised = may1 + randInt(rand, 0, 91) * DAY; // 1 May to 31 July
			const inJune = promised >= may1 + 31 * DAY && promised < may1 + 61 * DAY;
			const roll = careful && inJune ? 1 : rand();
			let delivered: string;
			if (roll < 0.04) {
				delivered = 'NULL';
			} else if (roll < 0.1) {
				// Late: from 00:00 the next day up to three days after.
				const t = promised + randInt(rand, 1, 3) * DAY + (rand() < 0.3 ? 0 : randInt(rand, 0, 86_399) * 1000);
				delivered = `'${pgTimestamp(new Date(t))}'`;
			} else {
				// On time: up to two days early, any time up to 23:59:59 on the promised date.
				const t = promised - randInt(rand, 0, 2) * DAY + (rand() < 0.1 ? 86_399_000 : randInt(rand, 25_200, 86_399) * 1000);
				delivered = `'${pgTimestamp(new Date(t))}'`;
			}
			const day = new Date(promised).toISOString().slice(0, 10);
			rows.push(`(${id++}, ${driver}, '${pick(rand, SERVICES)}', '${day}', ${delivered})`);
		}
	}
	return `INSERT INTO drivers VALUES\n${drivers.join(',\n')};\nINSERT INTO shipments VALUES\n${rows.join(',\n')};\n`;
}

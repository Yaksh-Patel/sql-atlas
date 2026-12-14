// Generated test: three years of business-day rates for six currencies, from a fixed seed.
import { randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Three years of rates';
export const checks =
	'About 4,000 business-day rates for six currencies over 2023 to 2025 (no weekends or holidays; one currency only from October 2025), with an exact tie on EUR\'s highest rate and on JPY\'s lowest, each across two years, the earlier day in the later-numbered month: catches the wrong tie-break, a month label without the year and monthly averages at scale.';

const DAY = 86_400_000;
const CURRENCIES: { code: string; start: number; from: string; drift: number }[] = [
	{ code: 'EUR', start: 1.165, from: '2023-01-02', drift: 0.0021 },
	{ code: 'USD', start: 1.272, from: '2023-01-02', drift: 0.0026 },
	{ code: 'JPY', start: 183.4, from: '2023-01-02', drift: 0.0031 },
	{ code: 'CHF', start: 0.921, from: '2023-01-02', drift: 0.0019 },
	{ code: 'SEK', start: 11.28, from: '2023-01-02', drift: 0.0028 },
	{ code: 'NZD', start: 2.118, from: '2025-10-01', drift: 0.0034 }
];

const iso = (t: number) => new Date(t).toISOString().slice(0, 10);

export default function generate(): string {
	const rand = seededRandom(111_2025);
	// Business days: weekdays, less the fixed bank holidays and a few others each year.
	const holidays = new Set<string>();
	for (const year of [2023, 2024, 2025]) {
		for (const md of ['01-01', '12-25', '12-26']) holidays.add(`${year}-${md}`);
		for (let k = 0; k < 5; k++) holidays.add(iso(Date.UTC(year, 0, 1) + randInt(rand, 0, 364) * DAY));
	}
	const days: string[] = [];
	for (let t = Date.UTC(2023, 0, 1); t <= Date.UTC(2025, 11, 31); t += DAY) {
		const dow = new Date(t).getUTCDay();
		if (dow !== 0 && dow !== 6 && !holidays.has(iso(t))) days.push(iso(t));
	}

	const rows: { code: string; day: string; open: number; close: number }[] = [];
	for (const c of CURRENCIES) {
		let close = c.start;
		const mine: typeof rows = [];
		for (const day of days) {
			if (day < c.from) continue;
			const open = close * (1 + (rand() - 0.5) * c.drift);
			close = open * (1 + (rand() - 0.5) * c.drift * 2);
			mine.push({ code: c.code, day, open: Math.round(open * 10_000) / 10_000, close: Math.round(close * 10_000) / 10_000 });
		}
		// An exact tie: another day, in another year, opens at the extreme too. Of the two, the
		// earlier one has the higher month number, so "latest" and "lowest month number" both miss it.
		const tie = (pickExtreme: (a: number, b: number) => boolean) => {
			let best = mine[0];
			for (const r of mine) if (pickExtreme(r.open, best.open)) best = r;
			const year = Number(best.day.slice(0, 4));
			const month = Number(best.day.slice(5, 7));
			const partners = mine.filter((r) => {
				const y = Number(r.day.slice(0, 4));
				const m = Number(r.day.slice(5, 7));
				return (y > year && m < month) || (y < year && m > month);
			});
			partners[Math.floor(rand() * partners.length)].open = best.open;
		};
		if (c.code === 'EUR') tie((a, b) => a > b);
		if (c.code === 'JPY') tie((a, b) => a < b);
		rows.push(...mine);
	}
	// Loaded in a shuffled order, not by date.
	for (let i = rows.length - 1; i > 0; i--) {
		const j = Math.floor(rand() * (i + 1));
		[rows[i], rows[j]] = [rows[j], rows[i]];
	}
	const values = rows.map((r) => `('${r.code}', '${r.day}', ${r.open.toFixed(4)}, ${r.close.toFixed(4)})`);
	return `INSERT INTO fx_rates VALUES\n${values.join(',\n')};\n`;
}

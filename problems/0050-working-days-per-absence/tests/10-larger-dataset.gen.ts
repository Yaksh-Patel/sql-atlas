// Generated test: five years of holidays for both regions and 900 absences, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'Holidays for 2021 to 2025 on both regions\' lists and 900 absences of every length: catches wrong grain, dropped rows and miscounted days at scale.';

const EW = 'England and Wales';
const SC = 'Scotland';
const BOTH = [EW, SC];

// [date, regions, name]: actual dates, with substitute days where a holiday falls on a weekend.
const HOLIDAYS: [string, string[], string][] = [
	['2021-01-01', BOTH, "New Year's Day"],
	['2021-01-02', [SC], '2nd January'],
	['2021-01-04', [SC], '2nd January (substitute day)'],
	['2021-04-02', BOTH, 'Good Friday'],
	['2021-04-05', [EW], 'Easter Monday'],
	['2021-05-03', BOTH, 'Early May bank holiday'],
	['2021-05-31', BOTH, 'Spring bank holiday'],
	['2021-08-02', [SC], 'Summer bank holiday'],
	['2021-08-30', [EW], 'Summer bank holiday'],
	['2021-11-30', [SC], "St Andrew's Day"],
	['2021-12-25', BOTH, 'Christmas Day'],
	['2021-12-26', BOTH, 'Boxing Day'],
	['2021-12-27', BOTH, 'Christmas Day (substitute day)'],
	['2021-12-28', BOTH, 'Boxing Day (substitute day)'],
	['2022-01-01', BOTH, "New Year's Day"],
	['2022-01-02', [SC], '2nd January'],
	['2022-01-03', BOTH, "New Year's Day (substitute day)"],
	['2022-01-04', [SC], '2nd January (substitute day)'],
	['2022-04-15', BOTH, 'Good Friday'],
	['2022-04-18', [EW], 'Easter Monday'],
	['2022-05-02', BOTH, 'Early May bank holiday'],
	['2022-06-02', BOTH, 'Spring bank holiday'],
	['2022-08-01', [SC], 'Summer bank holiday'],
	['2022-08-29', [EW], 'Summer bank holiday'],
	['2022-11-30', [SC], "St Andrew's Day"],
	['2022-12-25', BOTH, 'Christmas Day'],
	['2022-12-26', BOTH, 'Boxing Day'],
	['2022-12-27', BOTH, 'Christmas Day (substitute day)'],
	['2023-01-01', BOTH, "New Year's Day"],
	['2023-01-02', [EW], "New Year's Day (substitute day)"],
	['2023-01-02', [SC], '2nd January'],
	['2023-01-03', [SC], "New Year's Day (substitute day)"],
	['2023-04-07', BOTH, 'Good Friday'],
	['2023-04-10', [EW], 'Easter Monday'],
	['2023-05-01', BOTH, 'Early May bank holiday'],
	['2023-05-29', BOTH, 'Spring bank holiday'],
	['2023-08-07', [SC], 'Summer bank holiday'],
	['2023-08-28', [EW], 'Summer bank holiday'],
	['2023-11-30', [SC], "St Andrew's Day"],
	['2023-12-25', BOTH, 'Christmas Day'],
	['2023-12-26', BOTH, 'Boxing Day'],
	['2024-01-01', BOTH, "New Year's Day"],
	['2024-01-02', [SC], '2nd January'],
	['2024-03-29', BOTH, 'Good Friday'],
	['2024-04-01', [EW], 'Easter Monday'],
	['2024-05-06', BOTH, 'Early May bank holiday'],
	['2024-05-27', BOTH, 'Spring bank holiday'],
	['2024-08-05', [SC], 'Summer bank holiday'],
	['2024-08-26', [EW], 'Summer bank holiday'],
	['2024-11-30', [SC], "St Andrew's Day"],
	['2024-12-02', [SC], "St Andrew's Day (substitute day)"],
	['2024-12-25', BOTH, 'Christmas Day'],
	['2024-12-26', BOTH, 'Boxing Day'],
	['2025-01-01', BOTH, "New Year's Day"],
	['2025-01-02', [SC], '2nd January'],
	['2025-04-18', BOTH, 'Good Friday'],
	['2025-04-21', [EW], 'Easter Monday'],
	['2025-05-05', BOTH, 'Early May bank holiday'],
	['2025-05-26', BOTH, 'Spring bank holiday'],
	['2025-08-04', [SC], 'Summer bank holiday'],
	['2025-08-25', [EW], 'Summer bank holiday'],
	['2025-11-30', [SC], "St Andrew's Day"],
	['2025-12-01', [SC], "St Andrew's Day (substitute day)"],
	['2025-12-25', BOTH, 'Christmas Day'],
	['2025-12-26', BOTH, 'Boxing Day'],
];

const DAY = 86_400_000;
const isoDate = (t: number) => new Date(t).toISOString().slice(0, 10);

export default function generate(): string {
	const rand = seededRandom(20261206);
	const first = Date.UTC(2021, 0, 1);
	const last = Date.UTC(2025, 11, 31);
	const span = Math.round((last - first) / DAY);
	const absences: string[] = [];
	for (let id = 1; id <= 900; id++) {
		const r = rand();
		const kind = r < 0.55 ? 'annual' : r < 0.85 ? 'sick' : r < 0.95 ? 'unpaid' : 'parental';
		const length =
			kind === 'parental' ? randInt(rand, 28, 180)
			: kind === 'sick' ? pick(rand, [1, 1, 1, 2, 2, 3, 5, 8, 12])
			: randInt(rand, 1, 15);
		const start = first + randInt(rand, 0, span - length + 1) * DAY;
		const end = start + (length - 1) * DAY;
		absences.push(`(${id}, ${randInt(rand, 1, 400)}, '${kind}', '${isoDate(start)}', '${isoDate(end)}')`);
	}
	const holidays = HOLIDAYS.flatMap(([day, regions, label]) =>
		regions.map((region) => `('${day}', '${region}', '${label.replace(/'/g, "''")}')`),
	);
	return (
		`INSERT INTO absences VALUES\n${absences.join(',\n')};\n\n` +
		`INSERT INTO public_holidays VALUES\n${holidays.join(',\n')};\n`
	);
}

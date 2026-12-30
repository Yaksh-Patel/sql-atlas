import { describe, expect, it } from 'vitest';
import type { ProblemMeta } from './problems/types';
import type { ProblemProgress, Submission } from './progress/types';
import { highlightSql } from './sql-highlight';
import { addDays } from './progress/activity';
import {
	activityLevel,
	activitySummary,
	byCategory,
	byDifficulty,
	calendar,
	dayLabel,
	dayTip,
	nextUp,
	overall,
	activityOn,
	recentActivity,
	streaks,
	timeAgo
} from './stats';

const meta = (id: number, difficulty: ProblemMeta['difficulty'], categories: string[], added = '2026-12-01'): ProblemMeta => ({
	id,
	slug: `p${id}`,
	title: `Problem ${id}`,
	difficulty,
	categories,
	domain: 'retail',
	ordered: false,
	compareColumnNames: false,
	hints: [],
	added,
	testCount: 5
});
const problems = [
	meta(1, 'easy', ['joins']),
	meta(2, 'medium', ['joins', 'ranking'], '2026-12-03'),
	meta(3, 'hard', ['gaps-islands']),
	meta(4, 'easy', ['filtering'], '2026-12-02')
];
const difficulties = [
	{ slug: 'easy', label: 'Easy' },
	{ slug: 'medium', label: 'Medium' },
	{ slug: 'hard', label: 'Hard' }
];
const categories = [
	{ slug: 'filtering', label: 'Filtering' },
	{ slug: 'joins', label: 'Joins' },
	{ slug: 'having', label: 'HAVING' },
	{ slug: 'ranking', label: 'Ranking' },
	{ slug: 'gaps-islands', label: 'Gaps' }
];
const p = (status: ProblemProgress['status'], lastAttemptAt: string): ProblemProgress => ({
	status,
	lastAttemptAt,
	runs: 1,
	submits: 1
});

describe('progress summaries', () => {
	const prog = {
		p1: p('solved', '2026-12-01T10:00:00Z'),
		p2: p('attempted', '2026-12-02T10:00:00Z'),
		p4: p('attempted', '2026-12-03T10:00:00Z'),
		gone: p('solved', '2026-12-03T10:00:00Z') // a problem no longer in the index
	};

	it('counts only problems in the index', () => {
		expect(overall(problems, prog)).toEqual({ total: 4, solved: 1, attempted: 2 });
	});

	it('tallies by difficulty in taxonomy order and by category, skipping empty categories', () => {
		expect(byDifficulty(problems, difficulties, prog).map((d) => [d.slug, d.total, d.solved, d.attempted])).toEqual([
			['easy', 2, 1, 1],
			['medium', 1, 0, 1],
			['hard', 1, 0, 0]
		]);
		expect(byCategory(problems, categories, prog).map((c) => [c.slug, c.total, c.solved])).toEqual([
			['filtering', 1, 0],
			['joins', 2, 1],
			['ranking', 1, 0],
			['gaps-islands', 1, 0]
		]);
	});

	it('continues the latest unsolved attempt, else starts the easiest unsolved, else is done', () => {
		expect(nextUp(problems, prog)).toMatchObject({ kind: 'continue', problem: { id: 4 } });
		expect(nextUp(problems, { p1: prog.p1 })).toMatchObject({ kind: 'start', problem: { id: 4 } });
		expect(nextUp(problems, {})).toMatchObject({ kind: 'start', problem: { id: 1 } });
		const all = Object.fromEntries(problems.map((x) => [x.slug, p('solved', '2026-12-01T00:00:00Z')]));
		expect(nextUp(problems, all)).toEqual({ kind: 'done' });
	});

	it('merges submissions across problems, newest first', () => {
		const sub = (at: string): Submission => ({ at, verdict: 'wrong', code: '', passed: 0, total: 5 });
		const subs: Record<string, Submission[]> = {
			p1: [sub('2026-12-03T00:00:00Z'), sub('2026-12-01T00:00:00Z')],
			p3: [sub('2026-12-02T00:00:00Z')]
		};
		const got = recentActivity(problems, (s) => subs[s] ?? [], 2);
		expect(got.map((a) => [a.problem.id, a.at.slice(0, 10)])).toEqual([
			[1, '2026-12-03'],
			[3, '2026-12-02']
		]);
		expect(recentActivity(problems, (s) => subs[s] ?? [], Infinity).length).toBeGreaterThan(2);
	});
	it('one local day of them, by the clock and not by UTC', () => {
		const sub = (at: Date) => ({ at: at.toISOString(), verdict: 'wrong' as const, code: '', passed: 0, total: 5 });
		const list = recentActivity(
			problems,
			(s) => (s === 'p1' ? [sub(new Date(2026, 11, 3, 0, 5)), sub(new Date(2026, 11, 2, 23, 55))] : s === 'p2' ? [sub(new Date(2026, 11, 3, 23, 55))] : []),
			Infinity
		);
		expect(activityOn(list, '2026-12-03').map((a) => a.problem.id)).toEqual([2, 1]);
		expect(activityOn(list, '2026-12-01')).toEqual([]);
	});
});

describe('timeAgo', () => {
	const now = new Date(2026, 11, 5, 18, 0, 0);
	const ago = (ms: number) => new Date(now.getTime() - ms).toISOString();
	it('reads like a person would say it', () => {
		expect(timeAgo(ago(10_000), now)).toBe('just now');
		expect(timeAgo(ago(5 * 60_000), now)).toBe('5 min ago');
		expect(timeAgo(ago(3 * 3_600_000), now)).toBe('3 h ago');
		expect(timeAgo(new Date(2026, 11, 4, 9).toISOString(), now)).toBe('yesterday');
		expect(timeAgo(new Date(2026, 11, 1, 9).toISOString(), now)).toBe('4 days ago');
		expect(timeAgo(new Date(2026, 10, 20, 9).toISOString(), now)).toBe('20 Nov 2026');
		expect(timeAgo('nonsense', now)).toBe('');
	});
});

describe('highlightSql', () => {
	it('marks keywords, strings, numbers, comments and keeps the text intact', () => {
		const code = "SELECT name, count(*) -- n\nFROM t WHERE x = 'a' AND y > 2;";
		const segs = highlightSql(code);
		expect(segs.map((s) => s.text).join('')).toBe(code);
		const cls = (text: string) => segs.find((s) => s.text.includes(text))?.cls;
		expect(cls('SELECT')).toBe('syn-k');
		expect(cls("'a'")).toBe('syn-s');
		expect(cls('2')).toBe('syn-n');
		expect(cls('-- n')).toBe('syn-c');
	});
});

describe('activity calendar and streaks (chunk 12j)', () => {
	const d = (submits: number, runs = 0, solved = 0) => ({ runs, submits, solved });

	it('streaks: today counts, an empty today keeps yesterday’s streak, a gap ends it', () => {
		const log = {
			'2026-12-01': d(1),
			'2026-12-02': d(2),
			'2026-12-03': d(1),
			'2026-12-04': d(0, 5), // Runs only: not active, breaks the streak
			'2026-12-08': d(1),
			'2026-12-09': d(3)
		};
		expect(streaks(log, '2026-12-09')).toEqual({ current: 2, longest: 3 });
		expect(streaks(log, '2026-12-10')).toEqual({ current: 2, longest: 3 }); // today not yet
		expect(streaks(log, '2026-12-11')).toEqual({ current: 0, longest: 3 });
		expect(streaks({}, '2026-12-11')).toEqual({ current: 0, longest: 0 });
	});

	it('streaks run across month, year and leap-day edges, and DST days', () => {
		const run = (from: string, n: number) =>
			Object.fromEntries(Array.from({ length: n }, (_, i) => [addDays(from, i), d(1)]));
		expect(streaks(run('2026-12-30', 4), '2027-01-02')).toEqual({ current: 4, longest: 4 });
		expect(streaks(run('2028-02-27', 4), '2028-03-01')).toEqual({ current: 4, longest: 4 });
		expect(streaks(run('2026-03-07', 3), '2026-03-09')).toEqual({ current: 3, longest: 3 }); // US spring
		expect(streaks(run('2026-10-24', 3), '2026-10-26')).toEqual({ current: 3, longest: 3 }); // EU autumn
		expect(streaks({ ...run('2026-01-01', 30), ...run('2026-06-01', 5) }, '2026-12-01').longest).toBe(30);
	});

	it('shades by submissions in fixed steps', () => {
		expect([0, 1, 2, 3, 4, 6, 7, 40].map(activityLevel)).toEqual([0, 1, 2, 2, 3, 3, 4, 4]);
	});

	it('the grid: 53 Monday-first weeks ending with today’s week, future days empty', () => {
		const today = '2026-12-10'; // a Thursday
		const cal = calendar({ '2026-12-10': d(2), '2026-12-07': d(0, 3), '2025-12-08': d(1), '2025-12-07': d(9) }, today);
		expect(cal.weeks).toHaveLength(53);
		expect(cal.weeks.every((w) => w.days.length === 7)).toBe(true);
		expect(cal.first).toBe('2025-12-08'); // a Monday, 52 weeks before this week's
		expect(cal.weeks[0].days[0]?.day).toBe('2025-12-08');
		const last = cal.weeks[52].days;
		expect(last[3]).toMatchObject({ day: today, level: 2 });
		expect(last[0]).toMatchObject({ day: '2026-12-07', level: 0 }); // runs only: unshaded
		expect(last.slice(4)).toEqual([null, null, null]);
		expect(cal.activeDays).toBe(2); // 2025-12-07 is before the grid
	});

	it('month labels sit on the first week starting in a new month; a cramped first label goes', () => {
		const cal = calendar({}, '2026-12-10');
		const labels = cal.weeks.map((w, i) => (w.month ? `${i}:${w.month}` : '')).filter(Boolean);
		expect(labels[0]).toBe('0:Dec'); // 2025-12-08; Jan's first Monday is 4 weeks on
		expect(labels).toContain('4:Jan'); // Mon 5 Jan 2026
		expect(labels.at(-1)).toBe('52:Dec'); // Mon 7 Dec 2026, this week
		// Starting on Mon 28 Dec 2026, Jan arrives a week later: the first column's "Dec" is dropped.
		const tight = calendar({}, '2027-12-31');
		expect(tight.weeks[0].month).toBeUndefined();
		expect(tight.weeks[1].month).toBe('Jan');
	});

	it('labels, tooltips and the screen-reader summary', () => {
		expect(dayLabel('2026-12-04', '2026-12-10')).toBe('Fri 4 Dec');
		expect(dayLabel('2025-12-04', '2026-12-10')).toBe('Thu 4 Dec 2025');
		const day = (activity: ReturnType<typeof d>) => ({ day: '2026-12-04', activity, level: 0 as const });
		expect(dayTip(day(d(3, 0, 1)), '2026-12-10')).toBe('3 submissions, 1 solved · Fri 4 Dec');
		expect(dayTip(day(d(1, 4)), '2026-12-10')).toBe('1 submission, 4 runs · Fri 4 Dec');
		expect(dayTip(day(d(0)), '2026-12-10')).toBe('No submissions · Fri 4 Dec');
		const cal = calendar({ '2026-12-09': d(1), '2026-12-10': d(1) }, '2026-12-10');
		expect(activitySummary(cal, streaks({ '2026-12-09': d(1), '2026-12-10': d(1) }, '2026-12-10'))).toBe(
			'Active on 2 days in the last year; current streak 2 days, longest 2.'
		);
		expect(activitySummary(calendar({}, '2026-12-10'), { current: 0, longest: 0 })).toBe(
			'No submissions in the last year yet.'
		);
	});
});

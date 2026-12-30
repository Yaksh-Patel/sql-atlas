/**
 * Pure summaries of this browser's progress for the home and progress pages. Pages pass in the
 * problem index and `progress.all()`; nothing here touches storage.
 */
import type { Difficulty, ProblemMeta, TaxonomyEntry } from './problems/types';
import { addDays, daysBetween, dayMs, localDay, weekday } from './progress/activity';
import type { DayActivity, ProblemProgress, Submission } from './progress/types';

type Progress = Record<string, ProblemProgress>;

export interface Tally {
	total: number;
	solved: number;
	attempted: number;
}

function tally(problems: ProblemMeta[], prog: Progress): Tally {
	let solved = 0;
	let attempted = 0;
	for (const p of problems) {
		const s = prog[p.slug]?.status;
		if (s === 'solved') solved++;
		else if (s === 'attempted') attempted++;
	}
	return { total: problems.length, solved, attempted };
}

export const overall = (problems: ProblemMeta[], prog: Progress): Tally => tally(problems, prog);

/** One entry per difficulty in taxonomy order, including those with no problems yet. */
export function byDifficulty(
	problems: ProblemMeta[],
	difficulties: TaxonomyEntry[],
	prog: Progress
): (Tally & { slug: Difficulty; label: string })[] {
	return difficulties.map((d) => ({
		slug: d.slug as Difficulty,
		label: d.label,
		...tally(
			problems.filter((p) => p.difficulty === d.slug),
			prog
		)
	}));
}

/** Categories that have problems, in taxonomy order (a problem counts in each of its categories). */
export function byCategory(
	problems: ProblemMeta[],
	categories: TaxonomyEntry[],
	prog: Progress
): (Tally & TaxonomyEntry)[] {
	return categories
		.map((c) => ({
			...c,
			...tally(
				problems.filter((p) => p.categories.includes(c.slug)),
				prog
			)
		}))
		.filter((c) => c.total > 0);
}

export type NextUp =
	| { kind: 'continue'; problem: ProblemMeta; at: string }
	| { kind: 'start'; problem: ProblemMeta }
	| { kind: 'done' };

/**
 * Where "continue where you left off" points: the unsolved problem worked on most recently;
 * else the first unsolved problem by number (easiest first when nothing was tried); else done.
 */
export function nextUp(problems: ProblemMeta[], prog: Progress): NextUp {
	let best: { problem: ProblemMeta; at: string } | null = null;
	for (const p of problems) {
		const g = prog[p.slug];
		if (g?.status === 'attempted' && (!best || g.lastAttemptAt > best.at))
			best = { problem: p, at: g.lastAttemptAt };
	}
	if (best) return { kind: 'continue', ...best };
	const rank: Record<string, number> = { easy: 0, medium: 1, hard: 2 };
	const open = problems
		.filter((p) => prog[p.slug]?.status !== 'solved')
		.sort((a, b) => (rank[a.difficulty] ?? 9) - (rank[b.difficulty] ?? 9) || a.id - b.id);
	return open.length ? { kind: 'start', problem: open[0] } : { kind: 'done' };
}

export interface Activity extends Submission {
	problem: ProblemMeta;
}

/** Submissions across every problem, newest first; `limit` Infinity for all that are kept. */
export function recentActivity(
	problems: ProblemMeta[],
	submissions: (slug: string) => Submission[],
	limit = 10
): Activity[] {
	return problems
		.flatMap((problem) => submissions(problem.slug).map((s) => ({ ...s, problem })))
		.sort((a, b) => b.at.localeCompare(a.at))
		.slice(0, limit);
}

/** The ones made on one local day (a key from the activity log). */
export const activityOn = (list: Activity[], day: string) => list.filter((a) => localDay(a.at) === day);

/** "just now", "5 min ago", "3 h ago", "yesterday", "4 days ago", then "5 Dec 2026". */
export function timeAgo(iso: string, now: Date = new Date()): string {
	const then = new Date(iso);
	const s = Math.round((now.getTime() - then.getTime()) / 1000);
	if (Number.isNaN(s)) return '';
	if (s < 45) return 'just now';
	const m = Math.round(s / 60);
	if (m < 60) return `${m} min ago`;
	const h = Math.round(m / 60);
	if (h < 24) return `${h} h ago`;
	const day = (d: Date) => new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
	const days = Math.round((day(now) - day(then)) / 86_400_000);
	if (days <= 1) return 'yesterday';
	if (days < 7) return `${days} days ago`;
	return then.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' });
}

// ---- Activity calendar and streaks (chunk 12j) ----

type Log = Record<string, DayActivity>;

/** An active day has at least one Submit; Runs alone don't count (Yaksh can flip this). */
export const isActive = (d: DayActivity | undefined) => !!d && d.submits > 0;

export interface Streaks {
	/** Consecutive active days ending today, or ending yesterday while today is still young. */
	current: number;
	/** The longest run of consecutive active days in the whole log. */
	longest: number;
}

/** `today` is the browser's local day key (`localDay(new Date())`). */
export function streaks(log: Log, today: string): Streaks {
	const days = Object.keys(log)
		.filter((k) => isActive(log[k]) && !Number.isNaN(dayMs(k)))
		.sort();
	let longest = 0;
	let run = 0;
	let prev = '';
	for (const d of days) {
		run = prev && daysBetween(prev, d) === 1 ? run + 1 : 1;
		longest = Math.max(longest, run);
		prev = d;
	}
	// Today still counts until midnight: an empty today doesn't break yesterday's streak.
	let day = isActive(log[today]) ? today : addDays(today, -1);
	let current = 0;
	while (isActive(log[day])) {
		current++;
		day = addDays(day, -1);
	}
	return { current, longest };
}

/** Shade 0 (no submissions) to 4. Fixed steps, so a cell means the same thing every week. */
export function activityLevel(submits: number): 0 | 1 | 2 | 3 | 4 {
	if (submits <= 0) return 0;
	if (submits === 1) return 1;
	if (submits <= 3) return 2;
	if (submits <= 6) return 3;
	return 4;
}

export interface CalendarDay {
	day: string;
	activity: DayActivity;
	level: 0 | 1 | 2 | 3 | 4;
}

export interface CalendarWeek {
	/** Monday first; null for days after today. */
	days: (CalendarDay | null)[];
	/** Short month name on the first week that starts in a new month ("Dec"). */
	month?: string;
}

export interface Calendar {
	weeks: CalendarWeek[];
	/** Days in the grid with at least one Submit. */
	activeDays: number;
	first: string;
	last: string;
}

export const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const WEEKDAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const monthOf = (key: string) => Number(key.slice(5, 7)) - 1;

/**
 * `weeks` columns ending with the week that holds `today`, Monday first. A month label sits on
 * the first column whose Monday falls in a new month; the first column's own label is dropped
 * when the next one is too close to fit beside it.
 */
export function calendar(log: Log, today: string, weeks = 53): Calendar {
	const first = addDays(today, -weekday(today) - (weeks - 1) * 7);
	const out: CalendarWeek[] = [];
	let activeDays = 0;
	for (let w = 0; w < weeks; w++) {
		const monday = addDays(first, w * 7);
		const days: (CalendarDay | null)[] = [];
		for (let i = 0; i < 7; i++) {
			const day = addDays(monday, i);
			if (daysBetween(today, day) > 0) {
				days.push(null);
				continue;
			}
			const activity = log[day] ?? { runs: 0, submits: 0, solved: 0 };
			if (isActive(activity)) activeDays++;
			days.push({ day, activity, level: activityLevel(activity.submits) });
		}
		const week: CalendarWeek = { days };
		if (w === 0 || monthOf(monday) !== monthOf(addDays(monday, -7))) week.month = MONTHS[monthOf(monday)];
		out.push(week);
	}
	const next = out.findIndex((wk, i) => i > 0 && wk.month);
	if (next !== -1 && next < 3) delete out[0].month;
	return { weeks: out, activeDays, first, last: today };
}

/** "Thu 4 Dec", with the year when it isn't `today`'s year ("Thu 4 Dec 2025"). */
export function dayLabel(key: string, today: string): string {
	const d = new Date(dayMs(key));
	const base = `${WEEKDAYS[weekday(key)]} ${d.getUTCDate()} ${MONTHS[d.getUTCMonth()]}`;
	return key.slice(0, 4) === today.slice(0, 4) ? base : `${base} ${d.getUTCFullYear()}`;
}

const count = (n: number, one: string, many = `${one}s`) => `${n} ${n === 1 ? one : many}`;

/** A cell's tooltip: "3 submissions, 1 solved, 4 runs · Thu 4 Dec". */
export function dayTip(c: CalendarDay, today: string): string {
	const a = c.activity;
	const parts = [a.submits ? count(a.submits, 'submission') : 'No submissions'];
	if (a.solved) parts.push(`${a.solved} solved`);
	if (a.runs) parts.push(count(a.runs, 'run'));
	return `${parts.join(', ')} · ${dayLabel(c.day, today)}`;
}

/** What screen readers hear for the whole grid. */
export function activitySummary(cal: Calendar, s: Streaks): string {
	if (!cal.activeDays && !s.longest) return 'No submissions in the last year yet.';
	return `Active on ${count(cal.activeDays, 'day')} in the last year; current streak ${count(s.current, 'day')}, longest ${s.longest}.`;
}

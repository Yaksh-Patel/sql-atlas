/**
 * Pure summaries of this browser's progress for the home and progress pages. Pages pass in the
 * problem index and `progress.all()`; nothing here touches storage.
 */
import type { Difficulty, ProblemMeta, TaxonomyEntry } from './problems/types';
import type { ProblemProgress, Submission } from './progress/types';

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

/** The newest problem of each difficulty (newest added, then highest number), easiest first. */
export function featured(problems: ProblemMeta[], difficulties: TaxonomyEntry[]): ProblemMeta[] {
	return difficulties.flatMap((d) => {
		const pick = problems
			.filter((p) => p.difficulty === d.slug)
			.sort((a, b) => b.added.localeCompare(a.added) || b.id - a.id)[0];
		return pick ? [pick] : [];
	});
}

export interface Activity extends Submission {
	problem: ProblemMeta;
}

/** Submissions across every problem, newest first. */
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

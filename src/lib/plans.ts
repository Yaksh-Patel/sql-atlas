/**
 * Study plans (chunk 12e): pure helpers for the plan pages, the home band and the in-plan bar on
 * a problem page. Plans come from the problem index; progress from `progress.all()`. Nothing
 * here touches storage, and a plan needs no storage of its own: its progress is the problems'.
 */
import type { Plan, ProblemMeta } from './problems/types';
import type { ProblemProgress } from './progress/types';

type Progress = Record<string, ProblemProgress>;

/** The plan's problems in order. Slugs the index doesn't know are skipped (the build forbids them). */
export function planSteps(plan: Plan, problems: readonly ProblemMeta[]): ProblemMeta[] {
	const bySlug = new Map(problems.map((p) => [p.slug, p]));
	return plan.sections.flatMap((s) => s.problems.flatMap((slug) => bySlug.get(slug) ?? []));
}

export interface PlanTally {
	total: number;
	solved: number;
	attempted: number;
	easy: number;
	medium: number;
	hard: number;
	/** Solved steps per difficulty (they sum to `solved`). */
	solvedBy: Record<'easy' | 'medium' | 'hard', number>;
}

export function planTally(steps: readonly ProblemMeta[], prog: Progress): PlanTally {
	const t: PlanTally = {
		total: steps.length,
		solved: 0,
		attempted: 0,
		easy: 0,
		medium: 0,
		hard: 0,
		solvedBy: { easy: 0, medium: 0, hard: 0 }
	};
	for (const p of steps) {
		t[p.difficulty]++;
		const s = prog[p.slug]?.status;
		if (s === 'solved') {
			t.solved++;
			t.solvedBy[p.difficulty]++;
		} else if (s === 'attempted') t.attempted++;
	}
	return t;
}

/**
 * Where the plan's Continue button goes: the first step not yet solved, in plan order (a plan is
 * a path, so an attempted step later on doesn't jump the queue). Null when every step is solved.
 */
export function nextStep(steps: readonly ProblemMeta[], prog: Progress): { problem: ProblemMeta; step: number } | null {
	const at = steps.findIndex((p) => prog[p.slug]?.status !== 'solved');
	return at === -1 ? null : { problem: steps[at], step: at + 1 };
}

export interface PlanPosition {
	plan: Plan;
	/** 1-based. */
	step: number;
	total: number;
	prev: ProblemMeta | null;
	next: ProblemMeta | null;
}

/** A problem's place in a plan, or null when the plan doesn't exist or doesn't include it. */
export function planPosition(
	plans: readonly Plan[],
	planSlug: string | null,
	problemSlug: string,
	problems: readonly ProblemMeta[]
): PlanPosition | null {
	const plan = plans.find((p) => p.slug === planSlug);
	if (!plan) return null;
	const steps = planSteps(plan, problems);
	const i = steps.findIndex((p) => p.slug === problemSlug);
	if (i === -1) return null;
	return { plan, step: i + 1, total: steps.length, prev: steps[i - 1] ?? null, next: steps[i + 1] ?? null };
}

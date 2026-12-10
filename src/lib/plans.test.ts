import { describe, expect, it } from 'vitest';
import type { Plan, ProblemMeta } from './problems/types';
import type { ProblemProgress } from './progress/types';
import { nextStep, planPosition, planSteps, planTally } from './plans';

const meta = (id: number, difficulty: ProblemMeta['difficulty']): ProblemMeta => ({
	id,
	slug: `p${id}`,
	title: `Problem ${id}`,
	difficulty,
	categories: ['joins'],
	domain: 'retail',
	ordered: false,
	compareColumnNames: false,
	hints: [],
	added: '2026-12-01',
	testCount: 5
});
const problems = [meta(1, 'easy'), meta(2, 'medium'), meta(3, 'hard'), meta(4, 'easy')];
const plan: Plan = {
	slug: 'basics',
	title: 'Basics',
	blurb: 'A short path.',
	sections: [
		{ title: 'First', problems: ['p4', 'p1'] },
		{ title: null, problems: ['p3', 'gone'] }
	]
};
const st = (status: ProblemProgress['status']): ProblemProgress => ({
	status,
	lastAttemptAt: '2026-12-01T10:00:00Z',
	runs: 1,
	submits: 1
});

describe('plans', () => {
	it('lists steps in plan order across sections, skipping unknown slugs', () => {
		expect(planSteps(plan, problems).map((p) => p.slug)).toEqual(['p4', 'p1', 'p3']);
	});

	it('tallies progress and difficulty', () => {
		const t = planTally(planSteps(plan, problems), { p1: st('solved'), p3: st('attempted'), p2: st('solved') });
		expect(t).toEqual({ total: 3, solved: 1, attempted: 1, easy: 2, medium: 0, hard: 1, solvedBy: { easy: 1, medium: 0, hard: 0 } });
	});

	it('continues at the first unsolved step in order, not the latest attempt', () => {
		const steps = planSteps(plan, problems);
		expect(nextStep(steps, {})).toEqual({ problem: problems[3], step: 1 });
		expect(nextStep(steps, { p4: st('solved'), p3: st('attempted') })).toEqual({ problem: problems[0], step: 2 });
		expect(nextStep(steps, { p4: st('solved'), p1: st('solved'), p3: st('solved') })).toBeNull();
	});

	it('places a problem in a plan with its neighbours', () => {
		expect(planPosition([plan], 'basics', 'p1', problems)).toMatchObject({
			step: 2,
			total: 3,
			prev: { slug: 'p4' },
			next: { slug: 'p3' }
		});
		expect(planPosition([plan], 'basics', 'p4', problems)).toMatchObject({ step: 1, prev: null });
		expect(planPosition([plan], 'basics', 'p3', problems)).toMatchObject({ step: 3, next: null });
	});

	it('is null for an unknown plan or a problem outside it', () => {
		expect(planPosition([plan], 'nope', 'p1', problems)).toBeNull();
		expect(planPosition([plan], null, 'p1', problems)).toBeNull();
		expect(planPosition([plan], 'basics', 'p2', problems)).toBeNull();
	});
});

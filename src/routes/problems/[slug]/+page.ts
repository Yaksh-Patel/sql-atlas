// Prerendered for every slug the list page links to (the prerender crawl finds them all, and
// each workspace links its neighbours).
import { error } from '@sveltejs/kit';
import { loadIndex, loadProblem } from '#lib/problems/load.js';
import { planPosition } from '#lib/plans.js';
import type { ProblemMeta } from '#lib/problems/types.js';
import type { PageLoad } from './$types';

export const load: PageLoad = async ({ fetch, params }) => {
	const index = await loadIndex(fetch);
	const at = index.problems.findIndex((p) => p.slug === params.slug);
	if (at === -1) error(404, 'No such problem');
	const problem = await loadProblem(fetch, params.slug);
	const byId = [...index.problems].sort((a, b) => a.id - b.id);
	const i = byId.findIndex((p) => p.slug === params.slug);
	// This problem's place in every plan that includes it; the page picks one from ?plan= after
	// hydration (the prerendered HTML has no query string).
	const slim = (x: ProblemMeta | null) => (x ? { slug: x.slug, id: x.id, title: x.title } : null);
	const inPlans = Object.fromEntries(
		index.plans.flatMap((plan) => {
			const at = planPosition(index.plans, plan.slug, params.slug, index.problems);
			return at
				? [[plan.slug, { title: plan.title, step: at.step, total: at.total, prev: slim(at.prev), next: slim(at.next) }]]
				: [];
		})
	);
	return {
		problem,
		inPlans,
		prev: byId[i - 1] ?? null,
		next: byId[i + 1] ?? null,
		categories: index.categories,
		domains: index.domains
	};
};

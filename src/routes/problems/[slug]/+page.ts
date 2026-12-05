// Prerendered for every slug the list page links to (the prerender crawl finds them all, and
// each workspace links its neighbours).
import { error } from '@sveltejs/kit';
import { loadIndex, loadProblem } from '#lib/problems/load.js';
import type { PageLoad } from './$types';

export const load: PageLoad = async ({ fetch, params }) => {
	const index = await loadIndex(fetch);
	const at = index.problems.findIndex((p) => p.slug === params.slug);
	if (at === -1) error(404, 'No such problem');
	const problem = await loadProblem(fetch, params.slug);
	const byId = [...index.problems].sort((a, b) => a.id - b.id);
	const i = byId.findIndex((p) => p.slug === params.slug);
	return {
		problem,
		prev: byId[i - 1] ?? null,
		next: byId[i + 1] ?? null,
		categories: index.categories,
		domains: index.domains
	};
};

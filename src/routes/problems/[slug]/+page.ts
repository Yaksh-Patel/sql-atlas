// Placeholder until chunk 5 builds the workspace. Prerendered for every slug the list page
// links to (the prerender crawl finds them).
import { error } from '@sveltejs/kit';
import { loadIndex } from '#lib/problems/load.js';
import type { PageLoad } from './$types';

export const load: PageLoad = async ({ fetch, params }) => {
	const index = await loadIndex(fetch);
	const meta = index.problems.find((p) => p.slug === params.slug);
	if (!meta) error(404, 'No such problem');
	return { meta };
};

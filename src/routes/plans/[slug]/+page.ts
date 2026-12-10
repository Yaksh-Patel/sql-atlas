// Prerendered for every plan the /plans/ page (and the home band) links to.
import { error } from '@sveltejs/kit';
import { loadIndex } from '#lib/problems/load.js';
import type { PageLoad } from './$types';

export const load: PageLoad = async ({ fetch, params }) => {
	const index = await loadIndex(fetch);
	const plan = index.plans.find((p) => p.slug === params.slug);
	if (!plan) error(404, 'No such study plan');
	return { index, plan };
};

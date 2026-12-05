import { asset } from '$app/paths';
import { error } from '@sveltejs/kit';
import { DATA_VERSION, type ProblemIndex } from './types';

/**
 * Loads `static/data/index.json` (written by `npm run build:problems`). Called from universal
 * load functions: while prerendering, SvelteKit inlines the response into the page, so the
 * browser doesn't fetch it again on first load.
 */
export async function loadIndex(fetch: typeof globalThis.fetch): Promise<ProblemIndex> {
	const res = await fetch(asset('data/index.json'));
	if (!res.ok) error(500, `Problem index missing (HTTP ${res.status}). Run npm run build:problems.`);
	const index = (await res.json()) as ProblemIndex;
	if (index.dataVersion !== DATA_VERSION)
		error(500, `Problem index is data version ${index.dataVersion}; this site reads ${DATA_VERSION}.`);
	return index;
}

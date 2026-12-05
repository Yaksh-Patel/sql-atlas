import { version } from '$app/env';
import { asset } from '$app/paths';
import { error } from '@sveltejs/kit';
import { DATA_VERSION, type CompiledProblem, type ProblemIndex } from './types';

type Fetch = typeof globalThis.fetch;

/**
 * Fetches compiled data from `static/data/` (written by `npm run build:problems`). Called from
 * universal load functions: while prerendering, SvelteKit inlines the response into the page,
 * so the browser doesn't fetch it again on first load.
 *
 * The URL carries the build's version. GitHub Pages lets browsers cache files for 10 minutes,
 * so without it a page from a new deploy could read an old cached copy (and fail the
 * DATA_VERSION check, as happened after chunk 5). While prerendering, SvelteKit serves static
 * files by path and ignores the query.
 */
async function loadJson<T extends { dataVersion: number }>(fetch: Fetch, path: string): Promise<T> {
	// asset() is typed with the files in static/ at sync time; problem files are dynamic.
	const url = `${asset(path as Parameters<typeof asset>[0])}?v=${encodeURIComponent(version)}`;
	const res = await fetch(url);
	if (res.status === 404) error(404, 'Not found');
	if (!res.ok) error(500, `Couldn't load ${path} (HTTP ${res.status}). Run npm run build:problems.`);
	const data = (await res.json()) as T;
	if (data.dataVersion !== DATA_VERSION)
		error(500, `${path} is data version ${data.dataVersion}; this site reads ${DATA_VERSION}.`);
	return data;
}

export function loadIndex(fetch: Fetch): Promise<ProblemIndex> {
	return loadJson<ProblemIndex>(fetch, 'data/index.json');
}

export function loadProblem(fetch: Fetch, slug: string): Promise<CompiledProblem> {
	if (!/^[a-z0-9-]+$/.test(slug)) error(404, 'No such problem');
	return loadJson<CompiledProblem>(fetch, `data/problems/${slug}.json`);
}

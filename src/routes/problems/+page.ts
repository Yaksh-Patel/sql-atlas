import { loadIndex } from '#lib/problems/load.js';
import type { PageLoad } from './$types';

// Filters live in the query string, but the page is prerendered without one: the component
// reads the query in the browser after hydration. Don't read `url` here.
export const load: PageLoad = async ({ fetch }) => ({ index: await loadIndex(fetch) });

import { loadIndex } from '#lib/problems/load.js';
import type { PageLoad } from './$types';

export const load: PageLoad = async ({ fetch }) => ({ index: await loadIndex(fetch) });

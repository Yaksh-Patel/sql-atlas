/**
 * The site's one ProgressStore. Pages import `progress` from here and never touch storage.
 * Phase 2 sync will wrap this store (ARCHITECTURE §10).
 */
import { createLocalStore } from './local';
import type { ProgressStore } from './types';

const inBrowser = typeof window !== 'undefined';

export const progress: ProgressStore = createLocalStore({
	// Prerendering has no window: the store then works from memory (and holds nothing).
	storage: () => (inBrowser ? window.localStorage : null),
	events: inBrowser ? window : null,
	// After a solve, ask the browser to keep this origin's data under storage pressure. Chrome
	// decides silently; Firefox would put up a permission prompt mid-practice with no context
	// (checked in chunk 11), and only evicts unprotected data when the disk is short, so skip it.
	persist: () => {
		if (navigator.userAgent.includes('Firefox/')) return;
		const s = navigator.storage;
		s?.persisted?.().then((yes) => yes || s.persist?.()).catch(() => {});
	}
});

export type * from './types';
export { MAX_NOTE, ProgressFileError } from './merge';

/**
 * The site's one ProgressStore. Pages import `progress` from here and never touch storage.
 * Chunk 8 swaps the in-memory stub for the localStorage store.
 */
import { createMemoryStore } from './memory';
import type { ProgressStore } from './types';

export const progress: ProgressStore = createMemoryStore();

export type * from './types';

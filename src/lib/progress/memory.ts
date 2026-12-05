/**
 * In-memory ProgressStore: a stand-in until chunk 8 builds the localStorage store, and a
 * fixture for tests. Nothing survives a reload.
 */
import type { ProblemProgress, ProgressFile, ProgressStore, Verdict } from './types';

export function createMemoryStore(
	seed: Record<string, ProblemProgress> = {},
	now: () => string = () => new Date().toISOString()
): ProgressStore {
	const progress: Record<string, ProblemProgress> = structuredClone(seed);
	const drafts: Record<string, string> = {};
	const listeners = new Set<() => void>();
	const emit = () => listeners.forEach((cb) => cb());

	const touch = (slug: string): ProblemProgress =>
		(progress[slug] ??= { status: 'attempted', lastAttemptAt: '', runs: 0, submits: 0 });

	return {
		get: (slug) => progress[slug],
		all: () => ({ ...progress }),
		recordRun(slug) {
			const p = touch(slug);
			p.runs++;
			p.lastAttemptAt = now();
			emit();
		},
		recordSubmit(slug, code, verdict: Verdict) {
			const p = touch(slug);
			p.submits++;
			p.lastAttemptAt = now();
			if (verdict === 'accepted') {
				p.status = 'solved';
				p.firstSolvedAt ??= p.lastAttemptAt;
				p.bestCode = code;
			}
			emit();
		},
		saveDraft(slug, code) {
			drafts[slug] = code;
		},
		getDraft: (slug) => drafts[slug],
		export: (): ProgressFile => ({
			app: 'sql-atlas',
			version: 1,
			exportedAt: now(),
			progress: structuredClone(progress),
			drafts: { ...drafts }
		}),
		import() {
			throw new Error('Import arrives with the localStorage store (chunk 8).');
		},
		subscribe(cb) {
			listeners.add(cb);
			return () => listeners.delete(cb);
		}
	};
}

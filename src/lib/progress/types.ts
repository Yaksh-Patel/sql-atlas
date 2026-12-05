/**
 * The progress interface (ARCHITECTURE §7). UI code talks to a ProgressStore and nothing else,
 * so the localStorage store (chunk 8) and cloud sync (Phase 2) can replace the in-memory stub
 * without touching pages.
 */

export interface ProblemProgress {
	status: 'attempted' | 'solved';
	/** ISO timestamps. */
	firstSolvedAt?: string;
	lastAttemptAt: string;
	runs: number;
	submits: number;
	bestCode?: string;
}

export type Verdict = 'accepted' | 'wrong' | 'error' | 'timeout';

/** What export() writes and import() reads. Chunk 8 fixes the details. */
export interface ProgressFile {
	app: 'sql-atlas';
	version: number;
	exportedAt: string;
	progress: Record<string, ProblemProgress>;
	drafts: Record<string, string>;
}

export interface MergeReport {
	added: number;
	updated: number;
	unchanged: number;
}

export type Unsubscribe = () => void;

export interface ProgressStore {
	get(slug: string): ProblemProgress | undefined;
	all(): Record<string, ProblemProgress>;
	recordRun(slug: string, code: string): void;
	/** Sets attempted, or solved on an accepted verdict. */
	recordSubmit(slug: string, code: string, verdict: Verdict): void;
	/** The caller debounces. */
	saveDraft(slug: string, code: string): void;
	getDraft(slug: string): string | undefined;
	export(): ProgressFile;
	import(file: ProgressFile): MergeReport;
	/** Called after every change, including changes made in another tab. */
	subscribe(cb: () => void): Unsubscribe;
}

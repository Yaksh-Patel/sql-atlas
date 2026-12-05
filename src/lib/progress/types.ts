/**
 * The progress interface (ARCHITECTURE §7). UI code talks to a ProgressStore and nothing else,
 * so cloud sync (Phase 2) can wrap the localStorage store without touching pages.
 */

export interface ProblemProgress {
	status: 'attempted' | 'solved';
	/** ISO timestamps. */
	firstSolvedAt?: string;
	lastAttemptAt: string;
	runs: number;
	submits: number;
	/** The code of the last accepted submission. */
	bestCode?: string;
}

export type Verdict = 'accepted' | 'wrong' | 'error' | 'timeout';

/** One submission, kept per problem (the last SUBMISSIONS_KEPT). */
export interface Submission {
	/** ISO timestamp. */
	at: string;
	verdict: Verdict;
	code: string;
	/** Tests passed before the first failure (all of them when accepted). */
	passed: number;
	total: number;
	/** Total engine time when accepted. */
	ms?: number;
}

export interface SubmitDetail {
	passed: number;
	total: number;
	ms?: number;
}

export interface Draft {
	code: string;
	/** ISO timestamp; the newer draft wins a merge. */
	savedAt: string;
}

/** What export() writes and import() reads. Bump `version` with a migration in merge.ts. */
export interface ProgressFile {
	app: 'sql-atlas';
	version: number;
	exportedAt: string;
	progress: Record<string, ProblemProgress>;
	drafts: Record<string, Draft>;
	/** Absent from transfer links, which carry progress and drafts only. */
	submissions?: Record<string, Submission[]>;
}

export interface MergeReport {
	/** Problems new to this browser. */
	added: number;
	/** Problems that changed (status, counters, timestamps or best code). */
	updated: number;
	unchanged: number;
	/** Drafts taken from the file because they were newer (or missing here). */
	drafts: number;
	/** Submissions added to the history. */
	submissions: number;
}

export type Unsubscribe = () => void;

export interface ProgressStore {
	get(slug: string): ProblemProgress | undefined;
	all(): Record<string, ProblemProgress>;
	recordRun(slug: string, code: string): void;
	/** Sets attempted, or solved on an accepted verdict; adds to the submission history. */
	recordSubmit(slug: string, code: string, verdict: Verdict, detail?: SubmitDetail): void;
	/** Newest first. */
	submissions(slug: string): Submission[];
	/** The caller debounces. */
	saveDraft(slug: string, code: string): void;
	/** Drops the draft, e.g. when the editor is back to the starter code. */
	clearDraft(slug: string): void;
	getDraft(slug: string): string | undefined;
	export(): ProgressFile;
	/** Merges (ARCHITECTURE §7 rule); never loses local progress. Throws ProgressFileError. */
	import(file: unknown): MergeReport;
	/**
	 * Erases this browser's progress, drafts and submissions. Copies everything to a backup key
	 * first (as an export file), so a mistaken reset can still be recovered by hand.
	 */
	reset(): void;
	/** Called after every progress change, including changes made in another tab. */
	subscribe(cb: () => void): Unsubscribe;
}

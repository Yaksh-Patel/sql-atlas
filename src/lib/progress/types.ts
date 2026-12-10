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

/** `slow`: right output on every test, but past the time limit on one (not solved; chunk 12d). */
export type Verdict = 'accepted' | 'wrong' | 'error' | 'timeout' | 'slow';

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

/** A solver's own test data for one problem (chunk 12b): INSERT … VALUES text. */
export interface CustomTest {
	/** Unique per problem. The page keeps one test today; the store already keeps a list. */
	name: string;
	input: string;
	/** ISO timestamp; the newer one wins a merge. */
	savedAt: string;
}

/**
 * A bookmark's state (chunk 12i). Removing one keeps the entry with `on: false` and the time,
 * so importing an older file doesn't bring the bookmark back.
 */
export interface BookmarkMark {
	on: boolean;
	/** ISO timestamp of the last change; the newer one wins a merge. */
	at: string;
}

/** A private note on one problem (chunk 12i). Empty text is a cleared note, kept dated for merges. */
export interface Note {
	text: string;
	/** ISO timestamp; the newer one wins a merge. */
	savedAt: string;
}

/**
 * One local calendar day's activity (chunk 12j): Runs, Submits, and problems solved for the
 * first time that day.
 */
export interface DayActivity {
	runs: number;
	submits: number;
	solved: number;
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
	/** Added after launch without a version bump: older files and transfer links lack it. */
	customTests?: Record<string, CustomTest[]>;
	/** Chunk 12i, also without a version bump. Transfer links carry bookmarks but not notes. */
	bookmarks?: Record<string, BookmarkMark>;
	notes?: Record<string, Note>;
	/**
	 * Chunk 12j, also without a version bump: local day ("2026-12-10") → counts. Transfer links
	 * carry it. Files without it are back-filled from their submissions when imported.
	 */
	activity?: Record<string, DayActivity>;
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
	/** Custom tests taken from the file because they were newer (or missing here). */
	customTests: number;
	/** Problems whose bookmark was added or removed by the file. */
	bookmarks: number;
	/** Notes taken from the file because they were newer (or missing here). */
	notes: number;
	/** Days of the activity log that gained counts from the file. */
	activityDays: number;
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
	/** This problem's custom tests, in the order saved. */
	customTests(slug: string): CustomTest[];
	/** Adds or replaces (by name) one custom test. False if the browser refused (storage full). */
	saveCustomTest(slug: string, test: { name: string; input: string }): boolean;
	deleteCustomTest(slug: string, name: string): void;
	isBookmarked(slug: string): boolean;
	/** Bookmarked problems: slug → when bookmarked. */
	bookmarks(): Record<string, string>;
	/** False if the browser refused (storage full). */
	setBookmark(slug: string, on: boolean): boolean;
	/** This problem's note, '' when there is none. */
	note(slug: string): string;
	/** Problems with a non-empty note. */
	notedSlugs(): string[];
	/**
	 * The caller debounces. Empty text clears the note. False if the text is over MAX_NOTE or
	 * the browser refused (storage full).
	 */
	saveNote(slug: string, text: string): boolean;
	/**
	 * The per-day log (chunk 12j): local day → counts, days with no activity left out. Written
	 * by recordRun / recordSubmit; back-filled once from older progress on first use.
	 */
	activity(): Record<string, DayActivity>;
	export(): ProgressFile;
	/** Merges (ARCHITECTURE §7 rule); never loses local progress. Throws ProgressFileError. */
	import(file: unknown): MergeReport;
	/**
	 * Erases this browser's progress, drafts, submissions, custom tests, bookmarks, notes and activity log. Copies everything to a backup key
	 * first (as an export file), so a mistaken reset can still be recovered by hand.
	 */
	reset(): void;
	/** Called after every progress change, including changes made in another tab. */
	subscribe(cb: () => void): Unsubscribe;
}

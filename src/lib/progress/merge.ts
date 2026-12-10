/**
 * Pure rules for progress data: reading untrusted shapes (storage written by an older or newer
 * build, an imported file, a transfer link), schema migrations, and the merge rule shared by
 * import now and cloud sync later (ARCHITECTURE §7). No storage access here.
 */
import { backfillActivity, cleanActivity, mergeDay, sameDay } from './activity';
import type {
	BookmarkMark,
	DayActivity,
	CustomTest,
	Draft,
	MergeReport,
	Note,
	ProblemProgress,
	ProgressFile,
	Submission,
	Verdict
} from './types';

/** The schema version this build writes. Bump it together with a MIGRATIONS entry. */
export const SCHEMA_VERSION = 1;
export const SUBMISSIONS_KEPT = 20;
/** Custom tests kept per problem. */
export const CUSTOM_TESTS_KEPT = 10;
const MAX_TEST_NAME = 80;
/** Longer code is not stored (a draft this size is not a real answer, and quota is shared). */
export const MAX_CODE = 64 * 1024;
/**
 * Longest custom test input kept: room for a copy of the biggest generated test. Equal to
 * MAX_INPUT in custom-test.ts (a unit test checks; this module stays free of page code).
 */
export const MAX_TEST_INPUT = 512 * 1024;
/** Longest note kept (the Notes tab's textarea stops there). */
export const MAX_NOTE = 5000;

/** Migrations[n] turns a version-n object into version n+1. None yet: v1 is the first. */
export type Migration = (o: Record<string, unknown>) => Record<string, unknown>;
export const MIGRATIONS: Record<number, Migration> = {};

export class ProgressFileError extends Error {
	override name = 'ProgressFileError';
}

/** Everything the store holds, in one value (what merges operate on). */
export interface Snapshot {
	progress: Record<string, ProblemProgress>;
	drafts: Record<string, Draft>;
	submissions: Record<string, Submission[]>;
	customTests: Record<string, CustomTest[]>;
	/** Including removed ones (`on: false`), so a removal survives a merge. */
	bookmarks: Record<string, BookmarkMark>;
	/** Including cleared ones (empty text), for the same reason. */
	notes: Record<string, Note>;
	/** Local day → counts (chunk 12j). */
	activity: Record<string, DayActivity>;
}

export const emptySnapshot = (): Snapshot => ({
	progress: {},
	drafts: {},
	submissions: {},
	customTests: {},
	bookmarks: {},
	notes: {},
	activity: {}
});

const VERDICTS: readonly Verdict[] = ['accepted', 'wrong', 'error', 'timeout', 'slow'];
const SLUG = /^[a-z0-9][a-z0-9-]{0,99}$/;

export const isSlug = (s: string) => SLUG.test(s);
const isObj = (v: unknown): v is Record<string, unknown> =>
	typeof v === 'object' && v !== null && !Array.isArray(v);
const isTime = (v: unknown): v is string => typeof v === 'string' && !Number.isNaN(Date.parse(v));
const isCount = (v: unknown): v is number => Number.isSafeInteger(v) && (v as number) >= 0;
const isCode = (v: unknown): v is string => typeof v === 'string' && v.length <= MAX_CODE;
const time = (s: string) => Date.parse(s) || 0;

/** The later of two timestamps (the first on a tie or when neither parses). */
const later = (a: string, b: string) => (time(b) > time(a) ? b : a);

// ---- Reading untrusted data ----

/**
 * One problem's progress, repaired where possible. `lossy` is set when anything was changed or
 * dropped, so the caller can keep a backup of what it read.
 */
export function cleanEntry(v: unknown): { entry?: ProblemProgress; lossy: boolean } {
	if (!isObj(v)) return { lossy: true };
	let lossy = false;
	const fix = <T>(ok: boolean, value: T, fallback: T): T => {
		if (ok) return value;
		lossy = true;
		return fallback;
	};
	const firstSolvedAt =
		v.firstSolvedAt === undefined ? undefined : fix(isTime(v.firstSolvedAt), v.firstSolvedAt as string, undefined);
	const solved = v.status === 'solved' || (v.status !== 'attempted' && firstSolvedAt !== undefined);
	if (v.status !== 'solved' && v.status !== 'attempted') lossy = true;
	const entry: ProblemProgress = {
		status: solved ? 'solved' : 'attempted',
		lastAttemptAt: fix(isTime(v.lastAttemptAt), v.lastAttemptAt as string, ''),
		runs: fix(isCount(v.runs), v.runs as number, 0),
		submits: fix(isCount(v.submits), v.submits as number, 0)
	};
	if (firstSolvedAt !== undefined) entry.firstSolvedAt = firstSolvedAt;
	if (v.bestCode !== undefined) {
		const code = fix(isCode(v.bestCode), v.bestCode as string, undefined);
		if (code !== undefined) entry.bestCode = code;
	}
	return { entry, lossy };
}

export function cleanDraft(v: unknown): Draft | undefined {
	return isObj(v) && isCode(v.code) && isTime(v.savedAt) ? { code: v.code, savedAt: v.savedAt } : undefined;
}

export function cleanSubmission(v: unknown): Submission | undefined {
	if (!isObj(v) || !isTime(v.at) || !VERDICTS.includes(v.verdict as Verdict) || !isCode(v.code))
		return undefined;
	if (!isCount(v.passed) || !isCount(v.total)) return undefined;
	const s: Submission = { at: v.at, verdict: v.verdict as Verdict, code: v.code, passed: v.passed, total: v.total };
	if (typeof v.ms === 'number' && Number.isFinite(v.ms) && v.ms >= 0) s.ms = v.ms;
	return s;
}

/** Newest first, at most SUBMISSIONS_KEPT. */
export function cleanSubmissions(v: unknown): { list: Submission[]; lossy: boolean } {
	if (!Array.isArray(v)) return { list: [], lossy: true };
	const list = v.map(cleanSubmission).filter((s): s is Submission => !!s);
	return { list: sortSubs(list).slice(0, SUBMISSIONS_KEPT), lossy: list.length !== v.length };
}

export function cleanCustomTest(v: unknown): CustomTest | undefined {
	if (!isObj(v) || typeof v.name !== 'string' || typeof v.input !== 'string' || !isTime(v.savedAt)) return undefined;
	if (v.input.length > MAX_TEST_INPUT) return undefined;
	const name = v.name.trim();
	if (!name || name.length > MAX_TEST_NAME) return undefined;
	return { name, input: v.input, savedAt: v.savedAt };
}

/** Unique names (the newer copy of a repeated name wins), at most CUSTOM_TESTS_KEPT. */
export function cleanCustomTests(v: unknown): { list: CustomTest[]; lossy: boolean } {
	if (!Array.isArray(v)) return { list: [], lossy: true };
	const clean = v.map(cleanCustomTest).filter((t): t is CustomTest => !!t);
	const list = mergeCustomTests([], clean).list;
	return { list, lossy: list.length !== v.length };
}

export function cleanBookmark(v: unknown): BookmarkMark | undefined {
	return isObj(v) && typeof v.on === 'boolean' && isTime(v.at) ? { on: v.on, at: v.at } : undefined;
}

export function cleanNote(v: unknown): Note | undefined {
	if (!isObj(v) || typeof v.text !== 'string' || v.text.length > MAX_NOTE || !isTime(v.savedAt)) return undefined;
	return { text: v.text, savedAt: v.savedAt };
}

/** The stored bookmarks blob, slug → mark; damaged entries are dropped. */
export const cleanBookmarks = (v: unknown) => cleanMap(v, cleanBookmark).map;

const sortSubs = (list: Submission[]) => [...list].sort((a, b) => time(b.at) - time(a.at));

/** A slug-keyed map of cleaned values. `clean` may call `flag` when it repaired a value it kept. */
function cleanMap<T>(
	v: unknown,
	clean: (x: unknown, flag: () => void) => T | undefined
): { map: Record<string, T>; lossy: boolean } {
	const map: Record<string, T> = {};
	if (v === undefined) return { map, lossy: false };
	if (!isObj(v)) return { map, lossy: true };
	let lossy = false;
	const flag = () => (lossy = true);
	for (const [slug, x] of Object.entries(v)) {
		const c = isSlug(slug) ? clean(x, flag) : undefined;
		if (c === undefined) lossy = true;
		else map[slug] = c;
	}
	return { map, lossy };
}

const cleanProgressMap = (v: unknown) =>
	cleanMap(v, (x, flag) => {
		const r = cleanEntry(x);
		if (r.lossy) flag();
		return r.entry;
	});

// ---- Versions ----

export type Migrated =
	| { ok: true; data: Record<string, unknown>; from: number }
	| { ok: false; reason: 'unreadable' | 'newer'; version?: number };

/** Brings a versioned object up to SCHEMA_VERSION through the migration chain. */
export function migrate(raw: unknown, migrations: Record<number, Migration> = MIGRATIONS, target = SCHEMA_VERSION): Migrated {
	if (!isObj(raw) || !Number.isSafeInteger(raw.version) || (raw.version as number) < 1)
		return { ok: false, reason: 'unreadable' };
	const from = raw.version as number;
	if (from > target) return { ok: false, reason: 'newer', version: from };
	let data: Record<string, unknown> = raw;
	for (let v = from; v < target; v++) {
		const step = migrations[v];
		if (!step) return { ok: false, reason: 'unreadable', version: from };
		data = { ...step(data), version: v + 1 };
	}
	return { ok: true, data, from };
}

/**
 * The stored progress blob ({ version, progress }) as this build's shape. `backup` is set when
 * the caller should keep a copy of the raw text before writing over it: it was unreadable,
 * written by a newer build, migrated, or repaired.
 */
export function readStored(
	raw: string | null,
	migrations: Record<number, Migration> = MIGRATIONS,
	target = SCHEMA_VERSION
): { progress: Record<string, ProblemProgress>; backup: boolean } {
	if (raw === null) return { progress: {}, backup: false };
	let parsed: unknown;
	try {
		parsed = JSON.parse(raw);
	} catch {
		return { progress: {}, backup: true };
	}
	const m = migrate(parsed, migrations, target);
	if (!m.ok) {
		// A newer build's data: salvage what still reads as today's shape; the backup keeps the rest.
		const salvage = m.reason === 'newer' && isObj(parsed) ? cleanProgressMap(parsed.progress).map : {};
		return { progress: salvage, backup: true };
	}
	const r = cleanProgressMap(m.data.progress);
	return { progress: r.map, backup: r.lossy || m.from !== target };
}

/** An imported file or transfer payload, checked and brought up to date. Throws ProgressFileError. */
export function readProgressFile(raw: unknown, migrations: Record<number, Migration> = MIGRATIONS): Snapshot {
	if (!isObj(raw) || raw.app !== 'sql-atlas')
		throw new ProgressFileError("This isn't a SQL Atlas progress file.");
	const m = migrate(raw, migrations);
	if (!m.ok) {
		throw new ProgressFileError(
			m.reason === 'newer'
				? 'This file comes from a newer version of SQL Atlas. Reload the page and try again.'
				: "This progress file is damaged or from an unknown version, so it wasn't imported."
		);
	}
	const progress = cleanProgressMap(m.data.progress).map;
	const drafts = cleanMap(m.data.drafts, cleanDraft).map;
	const submissions = cleanMap(m.data.submissions, (x) => {
		const r = cleanSubmissions(x);
		return r.list.length ? r.list : undefined;
	}).map;
	const customTests = cleanMap(m.data.customTests, (x) => {
		const r = cleanCustomTests(x);
		return r.list.length ? r.list : undefined;
	}).map;
	const bookmarks = cleanBookmarks(m.data.bookmarks);
	const notes = cleanMap(m.data.notes, cleanNote).map;
	// Files from before chunk 12j: rebuild what their own history can date.
	const activity =
		m.data.activity === undefined ? backfillActivity({ progress, submissions }) : cleanActivity(m.data.activity);
	return { progress, drafts, submissions, customTests, bookmarks, notes, activity };
}

// ---- Merging ----

/** The ARCHITECTURE §7 rule for one problem. Symmetric except that ties keep `a`. */
export function mergeEntry(a: ProblemProgress | undefined, b: ProblemProgress | undefined): ProblemProgress | undefined {
	if (!a || !b) return a ?? b;
	const out: ProblemProgress = {
		status: a.status === 'solved' || b.status === 'solved' ? 'solved' : 'attempted',
		lastAttemptAt: later(a.lastAttemptAt, b.lastAttemptAt),
		runs: Math.max(a.runs, b.runs),
		submits: Math.max(a.submits, b.submits)
	};
	const firsts = [a.firstSolvedAt, b.firstSolvedAt].filter((t): t is string => !!t);
	if (firsts.length) out.firstSolvedAt = firsts.reduce((x, y) => (time(y) < time(x) ? y : x));
	// Best code: the side that attempted more recently, if it has one.
	const recent = time(b.lastAttemptAt) > time(a.lastAttemptAt) ? [b, a] : [a, b];
	const best = recent.find((p) => p.bestCode !== undefined)?.bestCode;
	if (best !== undefined) out.bestCode = best;
	return out;
}

/** Union by (time, code), newest first, at most SUBMISSIONS_KEPT. Returns how many were new. */
export function mergeSubmissions(a: Submission[], b: Submission[]): { list: Submission[]; added: number } {
	const key = (s: Submission) => `${s.at}\u0000${s.code}`;
	const seen = new Set(a.map(key));
	const fresh = b.filter((s) => !seen.has(key(s)));
	const list = sortSubs([...a, ...fresh]).slice(0, SUBMISSIONS_KEPT);
	const kept = new Set(list.map(key));
	return { list, added: fresh.filter((s) => kept.has(key(s))).length };
}

/**
 * Merges `b` into `a` by name: a name only in `b` is added, a name in both keeps the newer
 * savedAt (ties keep `a`). Order: `a`'s, then `b`'s new names. Returns how many came from `b`.
 */
export function mergeCustomTests(a: CustomTest[], b: CustomTest[]): { list: CustomTest[]; taken: number } {
	const list = [...a];
	let taken = 0;
	for (const t of b) {
		const i = list.findIndex((x) => x.name === t.name);
		if (i === -1) {
			if (list.length >= CUSTOM_TESTS_KEPT) continue;
			list.push(t);
			taken++;
		} else if (time(t.savedAt) > time(list[i].savedAt) && t.input !== list[i].input) {
			list[i] = t;
			taken++;
		}
	}
	return { list, taken };
}

const same = (x: ProblemProgress, y: ProblemProgress) =>
	x.status === y.status &&
	x.firstSolvedAt === y.firstSolvedAt &&
	x.lastAttemptAt === y.lastAttemptAt &&
	x.runs === y.runs &&
	x.submits === y.submits &&
	x.bestCode === y.bestCode;

/**
 * Merges `incoming` into `local`. Returns only what changed (`next` holds just the slugs to
 * write), so the store rewrites nothing it doesn't have to.
 */
export function mergeSnapshot(local: Snapshot, incoming: Snapshot): { next: Snapshot; report: MergeReport } {
	const next = emptySnapshot();
	const report: MergeReport = {
		added: 0,
		updated: 0,
		unchanged: 0,
		drafts: 0,
		submissions: 0,
		customTests: 0,
		bookmarks: 0,
		notes: 0,
		activityDays: 0
	};

	for (const [slug, theirs] of Object.entries(incoming.progress)) {
		const ours = local.progress[slug];
		const merged = mergeEntry(ours, theirs)!;
		if (!ours) report.added++;
		else if (same(ours, merged)) {
			report.unchanged++;
			continue;
		} else report.updated++;
		next.progress[slug] = merged;
	}
	for (const [slug, theirs] of Object.entries(incoming.drafts)) {
		const ours = local.drafts[slug];
		if (ours && (time(theirs.savedAt) <= time(ours.savedAt) || ours.code === theirs.code)) continue;
		next.drafts[slug] = theirs;
		report.drafts++;
	}
	for (const [slug, theirs] of Object.entries(incoming.submissions)) {
		const r = mergeSubmissions(local.submissions[slug] ?? [], theirs);
		if (!r.added) continue;
		next.submissions[slug] = r.list;
		report.submissions += r.added;
	}
	for (const [slug, theirs] of Object.entries(incoming.customTests)) {
		const r = mergeCustomTests(local.customTests[slug] ?? [], theirs);
		if (!r.taken) continue;
		next.customTests[slug] = r.list;
		report.customTests += r.taken;
	}
	// Bookmarks and notes: the newer change wins, removals included (ties keep local).
	for (const [slug, theirs] of Object.entries(incoming.bookmarks)) {
		const ours = local.bookmarks[slug];
		if (ours && (time(theirs.at) <= time(ours.at) || ours.on === theirs.on)) continue;
		next.bookmarks[slug] = theirs;
		if ((ours?.on ?? false) !== theirs.on) report.bookmarks++;
	}
	for (const [slug, theirs] of Object.entries(incoming.notes)) {
		const ours = local.notes[slug];
		if (ours && (time(theirs.savedAt) <= time(ours.savedAt) || ours.text === theirs.text)) continue;
		next.notes[slug] = theirs;
		if ((ours?.text ?? '') !== theirs.text) report.notes++;
	}
	// Activity: per day, the larger of each count, so the same events seen on both sides
	// aren't counted twice.
	for (const [day, theirs] of Object.entries(incoming.activity)) {
		const ours = local.activity[day];
		const merged = mergeDay(ours, theirs);
		if (ours && sameDay(ours, merged)) continue;
		next.activity[day] = merged;
		report.activityDays++;
	}
	return { next, report };
}

/** The file export() writes. */
export function toFile(s: Snapshot, exportedAt: string, withSubmissions = true): ProgressFile {
	const file: ProgressFile = {
		app: 'sql-atlas',
		version: SCHEMA_VERSION,
		exportedAt,
		progress: s.progress,
		drafts: s.drafts
	};
	if (withSubmissions) {
		file.submissions = s.submissions;
		file.customTests = s.customTests;
	}
	file.bookmarks = s.bookmarks;
	file.notes = s.notes;
	file.activity = s.activity;
	return file;
}

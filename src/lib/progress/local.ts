/**
 * The localStorage ProgressStore (ARCHITECTURE §7).
 *
 * Keys (never rename them after launch; that would orphan everyone's progress):
 *   sql-atlas:v1:progress          { version, progress: { slug: ProblemProgress } }
 *   sql-atlas:v1:draft:<slug>      { code, savedAt }   one key per draft, so typing never
 *                                                      rewrites the whole progress blob
 *   sql-atlas:v1:subs:<slug>       Submission[]        newest first, at most 20
 *   sql-atlas:v1:custom:<slug>     CustomTest[]        the solver's own test data (chunk 12b)
 *   sql-atlas:v1:bookmarks         { slug: { on, at } }  bookmarks, removed ones kept as
 *                                                      `on: false` so a merge can't revive them
 *   sql-atlas:v1:note:<slug>       { text, savedAt }   a private note (chunk 12i); empty text
 *                                                      is a cleared note, kept for merges
 *   sql-atlas:v1:activity          { "2026-12-10": { runs, submits, solved } }  per local day
 *                                                      (chunk 12j); back-filled from older
 *                                                      progress when the key is missing
 *   sql-atlas:v1:progress:backup:<time>                raw text kept whenever a load had to
 *                                                      repair, migrate or discard something,
 *                                                      and an export file before a reset
 *
 * Without usable storage (blocked, private mode, prerendering) it works from memory, so the
 * page still functions for the visit.
 */
import { STORAGE_PREFIX } from '../prefs';
import { backfillActivity, cleanActivity, emptyDay, localDay } from './activity';
import {
	ProgressFileError,
	SCHEMA_VERSION,
	SUBMISSIONS_KEPT,
	cleanCustomTests,
	cleanDraft,
	cleanSubmissions,
	CUSTOM_TESTS_KEPT,
	MAX_NOTE,
	MAX_TEST_INPUT,
	cleanBookmarks,
	cleanNote,
	isSlug,
	mergeSnapshot,
	readProgressFile,
	readStored,
	toFile,
	type Snapshot
} from './merge';
import type {
	BookmarkMark,
	CustomTest,
	DayActivity,
	Draft,
	Note,
	ProblemProgress,
	ProgressStore,
	Submission
} from './types';

export const PROGRESS_KEY = `${STORAGE_PREFIX}progress`;
export const BACKUP_PREFIX = `${PROGRESS_KEY}:backup:`;
const DRAFT_PREFIX = `${STORAGE_PREFIX}draft:`;
const SUBS_PREFIX = `${STORAGE_PREFIX}subs:`;
const CUSTOM_PREFIX = `${STORAGE_PREFIX}custom:`;
const NOTE_PREFIX = `${STORAGE_PREFIX}note:`;
export const BOOKMARKS_KEY = `${STORAGE_PREFIX}bookmarks`;
export const ACTIVITY_KEY = `${STORAGE_PREFIX}activity`;
export const draftKey = (slug: string) => `${DRAFT_PREFIX}${slug}`;
export const subsKey = (slug: string) => `${SUBS_PREFIX}${slug}`;
export const customKey = (slug: string) => `${CUSTOM_PREFIX}${slug}`;
export const noteKey = (slug: string) => `${NOTE_PREFIX}${slug}`;

/** A Storage held in memory: the fallback, and the fixture for tests. */
export class MemoryStorage implements Storage {
	#m = new Map<string, string>();
	get length() {
		return this.#m.size;
	}
	clear() {
		this.#m.clear();
	}
	getItem(k: string) {
		return this.#m.get(k) ?? null;
	}
	key(i: number) {
		return [...this.#m.keys()][i] ?? null;
	}
	removeItem(k: string) {
		this.#m.delete(k);
	}
	setItem(k: string, v: string) {
		this.#m.set(k, String(v));
	}
}

export interface LocalStoreOptions {
	/** Called once, on first use. Null, or a throw, means work from memory. */
	storage: () => Storage | null;
	now?: () => string;
	/** Called when a problem becomes solved (asks the browser not to evict the data). */
	persist?: () => void;
	/** Where `storage` events arrive (window); omitted in tests that don't need it. */
	events?: EventTarget | null;
}

export function createLocalStore(opts: LocalStoreOptions): ProgressStore & {
	/** For tests and the dev console: drops the cache as a `storage` event would. */
	reload(): void;
} {
	const now = opts.now ?? (() => new Date().toISOString());
	let store: Storage | undefined;
	let cache: Record<string, ProblemProgress> | null = null;
	/** Read on every list render, so kept parsed like the progress blob. */
	let marks: Record<string, BookmarkMark> | null = null;
	const listeners = new Set<() => void>();
	const emit = () => listeners.forEach((cb) => cb());

	function storage(): Storage {
		if (store) return store;
		let s: Storage | null = null;
		try {
			s = opts.storage();
			// Safari's old private mode exposes a Storage that throws on every write.
			if (s) {
				const probe = `${STORAGE_PREFIX}probe`;
				s.setItem(probe, '1');
				s.removeItem(probe);
			}
		} catch {
			s = null;
		}
		store = s ?? new MemoryStorage();
		if (s && opts.events) {
			opts.events.addEventListener('storage', (e) => {
				const ev = e as StorageEvent;
				if (ev.storageArea && ev.storageArea !== s) return;
				if (ev.key !== null && !ev.key.startsWith(STORAGE_PREFIX)) return;
				if (ev.key === null || ev.key === PROGRESS_KEY) cache = null;
				if (ev.key === null || ev.key === BOOKMARKS_KEY) marks = null;
				emit();
			});
		}
		return store;
	}

	const get = (k: string) => {
		try {
			return storage().getItem(k);
		} catch {
			return null;
		}
	};
	/** False when the browser refused (quota full); the change then lasts for this page only. */
	const set = (k: string, v: string) => {
		try {
			storage().setItem(k, v);
			return true;
		} catch {
			return false;
		}
	};
	const remove = (k: string) => {
		try {
			storage().removeItem(k);
		} catch {
			// Nothing to do.
		}
	};
	const keys = (prefix: string) => {
		const s = storage();
		const out: string[] = [];
		for (let i = 0; i < s.length; i++) {
			const k = s.key(i);
			if (k?.startsWith(prefix)) out.push(k);
		}
		return out;
	};
	const parse = (raw: string | null): unknown => {
		if (raw === null) return undefined;
		try {
			return JSON.parse(raw);
		} catch {
			return undefined;
		}
	};

	function load(): Record<string, ProblemProgress> {
		if (cache) return cache;
		const raw = get(PROGRESS_KEY);
		const r = readStored(raw);
		cache = r.progress;
		if (r.backup && raw !== null) {
			// Never drop data silently: keep what was there, then write the repaired version.
			set(`${BACKUP_PREFIX}${now()}`, raw);
			save();
		}
		return cache;
	}
	function save(): boolean {
		return set(PROGRESS_KEY, JSON.stringify({ version: SCHEMA_VERSION, progress: cache ?? {} }));
	}

	const touch = (slug: string): ProblemProgress =>
		(load()[slug] ??= { status: 'attempted', lastAttemptAt: '', runs: 0, submits: 0 });

	function readSubs(slug: string): Submission[] {
		const v = parse(get(subsKey(slug)));
		return v === undefined ? [] : cleanSubmissions(v).list;
	}
	function readDraft(slug: string): Draft | undefined {
		return cleanDraft(parse(get(draftKey(slug))));
	}
	function readCustom(slug: string): CustomTest[] {
		const v = parse(get(customKey(slug)));
		return v === undefined ? [] : cleanCustomTests(v).list;
	}
	const writeCustom = (slug: string, list: CustomTest[]) => {
		if (!list.length) {
			remove(customKey(slug));
			return true;
		}
		return set(customKey(slug), JSON.stringify(list));
	};

	const loadMarks = (): Record<string, BookmarkMark> => (marks ??= cleanBookmarks(parse(get(BOOKMARKS_KEY))));
	const saveMarks = () => set(BOOKMARKS_KEY, JSON.stringify(marks ?? {}));
	function readNote(slug: string): Note | undefined {
		return cleanNote(parse(get(noteKey(slug))));
	}

	/** Everything but the activity log (which back-fills from this). */
	function baseSnapshot(): Omit<Snapshot, 'activity'> {
		const drafts: Snapshot['drafts'] = {};
		for (const k of keys(DRAFT_PREFIX)) {
			const slug = k.slice(DRAFT_PREFIX.length);
			const d = readDraft(slug);
			if (d) drafts[slug] = d;
		}
		const submissions: Snapshot['submissions'] = {};
		for (const k of keys(SUBS_PREFIX)) {
			const slug = k.slice(SUBS_PREFIX.length);
			const list = readSubs(slug);
			if (list.length) submissions[slug] = list;
		}
		const customTests: Snapshot['customTests'] = {};
		for (const k of keys(CUSTOM_PREFIX)) {
			const slug = k.slice(CUSTOM_PREFIX.length);
			const list = readCustom(slug);
			if (list.length) customTests[slug] = list;
		}
		const notes: Snapshot['notes'] = {};
		for (const k of keys(NOTE_PREFIX)) {
			const slug = k.slice(NOTE_PREFIX.length);
			const n = readNote(slug);
			if (n) notes[slug] = n;
		}
		return {
			progress: structuredClone(load()),
			drafts,
			submissions,
			customTests,
			bookmarks: structuredClone(loadMarks()),
			notes
		};
	}

	/**
	 * Read fresh each time (another tab may have written it; it's small). A missing key means
	 * this browser has never kept a log: build one from the progress it already has. It's saved
	 * only when that found something, so progress written later by an older build's tab still
	 * gets back-filled; the first Run or Submit saves the log either way.
	 */
	function loadActivity(): Record<string, DayActivity> {
		const raw = get(ACTIVITY_KEY);
		if (raw !== null) return cleanActivity(parse(raw));
		const log = backfillActivity(baseSnapshot());
		if (Object.keys(log).length) set(ACTIVITY_KEY, JSON.stringify(log));
		return log;
	}
	/** Adds to today's counts. Back-fills first, so the event isn't counted twice. */
	function logActivity(at: string, add: Partial<DayActivity>) {
		const log = loadActivity();
		const day = localDay(at);
		if (!day) return;
		const d = (log[day] ??= emptyDay());
		for (const [k, n] of Object.entries(add) as [keyof DayActivity, number][]) d[k] += n;
		set(ACTIVITY_KEY, JSON.stringify(log));
	}

	function snapshot(): Snapshot {
		const base = baseSnapshot();
		return { ...base, activity: loadActivity() };
	}

	return {
		get: (slug) => load()[slug],
		all: () => ({ ...load() }),

		recordRun(slug) {
			const at = now();
			logActivity(at, { runs: 1 });
			const p = touch(slug);
			p.runs++;
			p.lastAttemptAt = at;
			save();
			emit();
		},

		recordSubmit(slug, code, verdict, detail) {
			const at = now();
			const newlySolved = verdict === 'accepted' && load()[slug]?.status !== 'solved';
			logActivity(at, newlySolved ? { submits: 1, solved: 1 } : { submits: 1 });
			const p = touch(slug);
			p.submits++;
			p.lastAttemptAt = at;
			if (verdict === 'accepted') {
				p.status = 'solved';
				p.firstSolvedAt ??= at;
				p.bestCode = code;
			}
			save();
			const sub: Submission = {
				at,
				verdict,
				code,
				passed: detail?.passed ?? 0,
				total: detail?.total ?? 0
			};
			if (detail?.ms !== undefined) sub.ms = detail.ms;
			set(subsKey(slug), JSON.stringify([sub, ...readSubs(slug)].slice(0, SUBMISSIONS_KEPT)));
			if (newlySolved) {
				try {
					opts.persist?.();
				} catch {
					// Best effort.
				}
			}
			emit();
		},

		submissions: (slug) => readSubs(slug),

		saveDraft(slug, code) {
			set(draftKey(slug), JSON.stringify({ code, savedAt: now() } satisfies Draft));
		},
		clearDraft(slug) {
			remove(draftKey(slug));
		},
		getDraft: (slug) => readDraft(slug)?.code,

		customTests: (slug) => readCustom(slug),
		saveCustomTest(slug, { name, input }) {
			// Longer text would be dropped as damaged when read back.
			if (input.length > MAX_TEST_INPUT || !name.trim()) return false;
			const list = readCustom(slug);
			const test: CustomTest = { name, input, savedAt: now() };
			const i = list.findIndex((t) => t.name === name);
			if (i === -1) {
				if (list.length >= CUSTOM_TESTS_KEPT) return false;
				list.push(test);
			} else list[i] = test;
			return writeCustom(slug, list);
		},
		deleteCustomTest(slug, name) {
			writeCustom(slug, readCustom(slug).filter((t) => t.name !== name));
		},

		isBookmarked: (slug) => loadMarks()[slug]?.on === true,
		bookmarks() {
			const out: Record<string, string> = {};
			for (const [slug, m] of Object.entries(loadMarks())) if (m.on) out[slug] = m.at;
			return out;
		},
		setBookmark(slug, on) {
			const all = loadMarks();
			if ((all[slug]?.on ?? false) === on) return true;
			all[slug] = { on, at: now() };
			const ok = saveMarks();
			emit();
			return ok;
		},

		note: (slug) => readNote(slug)?.text ?? '',
		notedSlugs: () =>
			keys(NOTE_PREFIX)
				.map((k) => k.slice(NOTE_PREFIX.length))
				.filter((slug) => !!readNote(slug)?.text),
		saveNote(slug, text) {
			if (text.length > MAX_NOTE) return false;
			const old = readNote(slug);
			if ((old?.text ?? '') === text) return true;
			// A note never written needs no cleared marker; one that existed keeps a dated empty one.
			if (!text && !old) return true;
			return set(noteKey(slug), JSON.stringify({ text, savedAt: now() } satisfies Note));
		},

		activity: () => loadActivity(),

		export: () => toFile(snapshot(), now()),

		import(file) {
			const incoming = readProgressFile(file);
			const { next, report } = mergeSnapshot(snapshot(), incoming);
			const progress = load();
			Object.assign(progress, next.progress);
			let ok = Object.keys(next.progress).length ? save() : true;
			for (const [slug, d] of Object.entries(next.drafts))
				if (isSlug(slug)) ok = set(draftKey(slug), JSON.stringify(d)) && ok;
			for (const [slug, list] of Object.entries(next.submissions))
				if (isSlug(slug)) ok = set(subsKey(slug), JSON.stringify(list)) && ok;
			for (const [slug, list] of Object.entries(next.customTests))
				if (isSlug(slug)) ok = writeCustom(slug, list) && ok;
			for (const [slug, n] of Object.entries(next.notes))
				if (isSlug(slug)) ok = set(noteKey(slug), JSON.stringify(n)) && ok;
			if (Object.keys(next.bookmarks).length) {
				Object.assign(loadMarks(), next.bookmarks);
				ok = saveMarks() && ok;
			}
			if (Object.keys(next.activity).length)
				ok = set(ACTIVITY_KEY, JSON.stringify({ ...loadActivity(), ...next.activity })) && ok;
			if (!ok) {
				throw new ProgressFileError(
					"This browser's storage is full, so only part of the file was saved. Free some space and import again."
				);
			}
			emit();
			return report;
		},

		reset() {
			const backup = JSON.stringify(toFile(snapshot(), now()));
			// A full storage can refuse the backup; the visitor typed a confirm, so reset anyway.
			set(`${BACKUP_PREFIX}${now()}`, backup);
			remove(PROGRESS_KEY);
			remove(BOOKMARKS_KEY);
			// An empty log rather than no key: no key means "back-fill on first use".
			set(ACTIVITY_KEY, '{}');
			const perProblem = [DRAFT_PREFIX, SUBS_PREFIX, CUSTOM_PREFIX, NOTE_PREFIX].flatMap(keys);
			for (const k of perProblem) remove(k);
			cache = {};
			marks = {};
			emit();
		},

		subscribe(cb) {
			storage(); // start listening for other tabs
			listeners.add(cb);
			return () => listeners.delete(cb);
		},

		reload() {
			cache = null;
			marks = null;
			emit();
		}
	};
}

/** A store held in memory only (tests, and anywhere without a window). */
export const createMemoryStore = (now?: () => string) =>
	createLocalStore({ storage: () => new MemoryStorage(), now });

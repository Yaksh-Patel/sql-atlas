import { describe, expect, it, vi } from 'vitest';
import {
	ACTIVITY_KEY,
	BACKUP_PREFIX,
	MemoryStorage,
	PROGRESS_KEY,
	createLocalStore,
	createMemoryStore,
	BOOKMARKS_KEY,
	draftKey,
	noteKey,
	subsKey
} from './local';
import { localDay } from './activity';
import { MAX_NOTE, ProgressFileError, SUBMISSIONS_KEPT } from './merge';
import { decodeTransfer, encodeTransfer, transferPayload } from './transfer';

const at = (n: number) => new Date(Date.UTC(2026, 11, 1, 0, 0, n)).toISOString();

function setup(storage: Storage = new MemoryStorage()) {
	let t = 0;
	const events = new EventTarget();
	const persist = vi.fn();
	const store = createLocalStore({ storage: () => storage, now: () => at(++t), persist, events });
	return { store, storage, events, persist };
}

describe('local progress store', () => {
	it('records attempts and solves and notifies subscribers', () => {
		const store = createMemoryStore((() => {
			let t = 0;
			return () => at(++t);
		})());
		let calls = 0;
		const off = store.subscribe(() => calls++);
		store.recordRun('x', 'SELECT 1');
		store.recordSubmit('x', 'SELECT 1', 'wrong');
		expect(store.get('x')).toMatchObject({ status: 'attempted', runs: 1, submits: 1 });
		store.recordSubmit('x', 'SELECT 2', 'accepted');
		store.recordSubmit('x', 'SELECT 3', 'wrong');
		expect(store.get('x')).toMatchObject({
			status: 'solved',
			firstSolvedAt: at(3),
			lastAttemptAt: at(4),
			bestCode: 'SELECT 2'
		});
		off();
		store.recordRun('x', '');
		expect(calls).toBe(4);
	});

	it('a slow submission is kept, survives a reload, and does not solve', () => {
		const { store, storage } = setup();
		store.recordSubmit('a', 'SELECT 1', 'slow', { passed: 9, total: 9 });
		expect(store.get('a')).toMatchObject({ status: 'attempted', submits: 1 });
		const { store: again } = setup(storage);
		expect(again.submissions('a')).toMatchObject([{ verdict: 'slow', passed: 9, total: 9 }]);
	});

	it('writes namespaced, versioned keys that a fresh store reads back', () => {
		const { store, storage } = setup();
		store.recordSubmit('a', 'SELECT 1', 'accepted', { passed: 3, total: 3, ms: 12 });
		store.saveDraft('a', 'SELECT 2');
		expect(JSON.parse(storage.getItem(PROGRESS_KEY)!)).toMatchObject({
			version: 1,
			progress: { a: { status: 'solved' } }
		});
		expect(storage.getItem(draftKey('a'))).not.toBeNull();
		expect(storage.getItem(subsKey('a'))).not.toBeNull();
		for (let i = 0; i < storage.length; i++) expect(storage.key(i)).toMatch(/^sql-atlas:v1:/);

		const again = setup(storage).store;
		expect(again.get('a')?.status).toBe('solved');
		expect(again.getDraft('a')).toBe('SELECT 2');
		expect(again.submissions('a')[0]).toMatchObject({ verdict: 'accepted', passed: 3, total: 3, ms: 12 });
	});

	it(`keeps the last ${SUBMISSIONS_KEPT} submissions, newest first`, () => {
		const { store } = setup();
		for (let i = 0; i < SUBMISSIONS_KEPT + 5; i++) store.recordSubmit('a', `SELECT ${i}`, 'wrong', { passed: 1, total: 4 });
		const list = store.submissions('a');
		expect(list).toHaveLength(SUBMISSIONS_KEPT);
		expect(list[0].code).toBe(`SELECT ${SUBMISSIONS_KEPT + 4}`);
		expect(store.get('a')?.submits).toBe(SUBMISSIONS_KEPT + 5);
	});

	it('saves, replaces and clears drafts without touching progress', () => {
		const { store, storage } = setup();
		const calls = vi.fn();
		store.subscribe(calls);
		store.saveDraft('a', 'one');
		store.saveDraft('a', 'two');
		expect(store.getDraft('a')).toBe('two');
		store.clearDraft('a');
		expect(store.getDraft('a')).toBeUndefined();
		expect(storage.getItem(PROGRESS_KEY)).toBeNull();
		expect(calls).not.toHaveBeenCalled();
	});

	it('asks to persist storage only when a problem becomes solved', () => {
		const { store, persist } = setup();
		store.recordSubmit('a', 'x', 'wrong');
		store.recordSubmit('a', 'x', 'accepted');
		store.recordSubmit('a', 'x', 'accepted');
		store.recordSubmit('b', 'x', 'accepted');
		expect(persist).toHaveBeenCalledTimes(2);
	});

	it('picks up another tab’s changes from the storage event', () => {
		const storage = new MemoryStorage();
		const a = setup(storage);
		const b = setup(storage);
		const seen = vi.fn();
		b.store.subscribe(seen);
		expect(b.store.get('x')).toBeUndefined(); // b has now cached an empty map

		a.store.recordSubmit('x', 'SELECT 1', 'accepted');
		expect(b.store.get('x')).toBeUndefined(); // still cached
		const ev = Object.assign(new Event('storage'), { key: PROGRESS_KEY, storageArea: storage });
		b.events.dispatchEvent(ev);
		expect(seen).toHaveBeenCalledTimes(1);
		expect(b.store.get('x')?.status).toBe('solved');

		// Other sites on the origin don't wake us.
		b.events.dispatchEvent(Object.assign(new Event('storage'), { key: 'theme', storageArea: storage }));
		expect(seen).toHaveBeenCalledTimes(1);
	});

	it('backs up damaged data before repairing it, and never loses it', () => {
		const storage = new MemoryStorage();
		const raw = JSON.stringify({ version: 1, progress: { a: { status: 'solved', lastAttemptAt: at(1), runs: 'x', submits: 1 } } });
		storage.setItem(PROGRESS_KEY, raw);
		const { store } = setup(storage);
		expect(store.get('a')).toMatchObject({ status: 'solved', runs: 0, submits: 1 });
		const backups = Array.from({ length: storage.length }, (_, i) => storage.key(i)!).filter((k) =>
			k.startsWith(BACKUP_PREFIX)
		);
		expect(backups).toHaveLength(1);
		expect(storage.getItem(backups[0])).toBe(raw);
		// The repaired blob is written back, so the next visit doesn't back up again.
		expect(JSON.parse(storage.getItem(PROGRESS_KEY)!).progress.a.runs).toBe(0);
	});

	it('backs up a newer build’s data rather than overwriting it unseen', () => {
		const storage = new MemoryStorage();
		const raw = JSON.stringify({ version: 2, progress: {}, newThing: [1] });
		storage.setItem(PROGRESS_KEY, raw);
		setup(storage).store.all();
		const values = Array.from({ length: storage.length }, (_, i) => storage.getItem(storage.key(i)!));
		expect(values).toContain(raw);
	});

	it('resets everything but keeps a backup that imports it all back', () => {
		const { store, storage } = setup();
		storage.setItem('sql-atlas:v1:prefs', '{"theme":"dark"}');
		store.recordSubmit('a', 'SELECT 1', 'accepted', { passed: 3, total: 3 });
		store.saveDraft('b', 'SELECT 2');
		let calls = 0;
		store.subscribe(() => calls++);
		store.reset();
		expect(calls).toBe(1);
		expect(store.all()).toEqual({});
		expect(store.getDraft('b')).toBeUndefined();
		expect(store.submissions('a')).toEqual([]);
		expect(storage.getItem('sql-atlas:v1:prefs')).toBe('{"theme":"dark"}');
		const keys = Array.from({ length: storage.length }, (_, i) => storage.key(i)!);
		const backups = keys.filter((k) => k.startsWith(BACKUP_PREFIX));
		expect(backups).toHaveLength(1);
		// The activity log stays as an empty one, so it isn't back-filled again.
		expect(keys.filter((k) => !k.startsWith(BACKUP_PREFIX)).sort()).toEqual([ACTIVITY_KEY, 'sql-atlas:v1:prefs']);
		expect(store.activity()).toEqual({});

		const report = store.import(JSON.parse(storage.getItem(backups[0])!));
		expect(report).toMatchObject({ added: 1, drafts: 1, submissions: 1 });
		expect(setup(storage).store.get('a')?.status).toBe('solved');
	});

	it('falls back to memory when storage is blocked', () => {
		const store = createLocalStore({
			storage: () => {
				throw new DOMException('denied', 'SecurityError');
			}
		});
		store.recordSubmit('a', 'x', 'accepted');
		store.saveDraft('a', 'y');
		expect(store.get('a')?.status).toBe('solved');
		expect(store.getDraft('a')).toBe('y');
	});

	it('keeps working for the visit when writes fail (quota full)', () => {
		const storage = new MemoryStorage();
		const { store } = setup(storage);
		store.all();
		storage.setItem = () => {
			throw new DOMException('full', 'QuotaExceededError');
		};
		store.recordSubmit('a', 'x', 'accepted');
		expect(store.get('a')?.status).toBe('solved');
	});
});

describe('export and import', () => {
	it('round-trips everything through a file into an empty browser', () => {
		const a = setup().store;
		a.recordRun('one', 'x');
		a.recordSubmit('one', 'SELECT 1', 'accepted', { passed: 2, total: 2, ms: 5 });
		a.recordSubmit('two', 'SELECT 2', 'wrong', { passed: 1, total: 3 });
		a.saveDraft('two', 'SELECT 3');
		const file = JSON.parse(JSON.stringify(a.export()));

		const b = setup().store;
		const report = b.import(file);
		expect(report).toEqual({
			added: 2,
			updated: 0,
			unchanged: 0,
			drafts: 1,
			submissions: 2,
			customTests: 0,
			bookmarks: 0,
			notes: 0,
			activityDays: 1
		});
		expect(b.all()).toEqual(a.all());
		expect(b.getDraft('two')).toBe('SELECT 3');
		expect(b.submissions('one')).toEqual(a.submissions('one'));
	});

	it('merges into existing progress and reports a second import as unchanged', () => {
		const a = setup().store;
		a.recordSubmit('one', 'SELECT 1', 'accepted');
		const b = setup().store;
		b.recordRun('one', 'x');
		b.recordRun('one', 'x');
		const calls = vi.fn();
		b.subscribe(calls);

		expect(b.import(a.export())).toMatchObject({ added: 0, updated: 1 });
		expect(b.get('one')).toMatchObject({ status: 'solved', runs: 2, submits: 1 });
		expect(calls).toHaveBeenCalledTimes(1);
		expect(b.import(a.export())).toMatchObject({ added: 0, updated: 0, unchanged: 1, submissions: 0 });
	});

	it('rejects a file that is not ours and changes nothing', () => {
		const { store, storage } = setup();
		expect(() => store.import({ app: 'other' })).toThrow(ProgressFileError);
		expect(storage.length).toBe(0);
	});

	it('round-trips progress and drafts through a transfer link, without the history', async () => {
		const a = setup().store;
		a.saveCustomTest('one', { name: 'Custom test', input: 'INSERT INTO t VALUES (1);' });
		a.recordSubmit('one', 'SELECT 1', 'accepted', { passed: 1, total: 1 });
		a.saveDraft('one', 'SELECT 2 -- naïve ✓');
		const payload = await encodeTransfer(a.export());
		expect(payload).toMatch(/^1[A-Za-z0-9_-]+$/);
		expect(transferPayload(`#import=${payload}`)).toBe(payload);

		const b = setup().store;
		const report = b.import(await decodeTransfer(payload));
		expect(report).toMatchObject({ added: 1, drafts: 1, submissions: 0, customTests: 0 });
		expect(b.get('one')?.status).toBe('solved');
		expect(b.getDraft('one')).toBe('SELECT 2 -- naïve ✓');
	});

	it('rejects a cut-off or tampered transfer link with a readable message', async () => {
		const payload = await encodeTransfer(setup().store.export());
		await expect(decodeTransfer(payload.slice(0, -4))).rejects.toThrow(/transfer link/);
		await expect(decodeTransfer('2abc')).rejects.toThrow(/transfer link/);
		await expect(decodeTransfer('1a b')).rejects.toThrow(/transfer link/);
		expect(transferPayload('#other=1')).toBeNull();
	});
});

describe('custom tests', () => {
	const T = 'Custom test';
	it('save, replace by name, list in order, delete (the key goes when the list is empty)', () => {
		const { store, storage } = setup();
		expect(store.customTests('a')).toEqual([]);
		expect(store.saveCustomTest('a', { name: T, input: 'INSERT INTO t VALUES (1);' })).toBe(true);
		expect(store.saveCustomTest('a', { name: 'Other', input: 'x' })).toBe(true);
		expect(store.saveCustomTest('a', { name: T, input: 'INSERT INTO t VALUES (2);' })).toBe(true);
		expect(store.customTests('a').map((t) => [t.name, t.input])).toEqual([
			[T, 'INSERT INTO t VALUES (2);'],
			['Other', 'x']
		]);
		expect(storage.getItem('sql-atlas:v1:custom:a')).not.toBeNull();
		store.deleteCustomTest('a', T);
		store.deleteCustomTest('a', 'Other');
		expect(store.customTests('a')).toEqual([]);
		expect(storage.getItem('sql-atlas:v1:custom:a')).toBeNull();
	});

	it('refuses text too long to read back, and a full storage', () => {
		const { store, storage } = setup();
		expect(store.saveCustomTest('a', { name: T, input: 'x'.repeat(512 * 1024) })).toBe(true);
		expect(store.saveCustomTest('a', { name: T, input: 'x'.repeat(512 * 1024 + 1) })).toBe(false);
		store.customTests('a'); // binds the store to this storage before it fills up
		storage.setItem = () => {
			throw new DOMException('full', 'QuotaExceededError');
		};
		expect(store.saveCustomTest('a', { name: T, input: 'x' })).toBe(false);
	});

	it('travel in an export file, are merged on import, and are erased (with a backup) by reset', () => {
		const a = setup().store;
		a.saveCustomTest('one', { name: T, input: 'INSERT INTO t VALUES (1);' });
		const file = JSON.parse(JSON.stringify(a.export()));
		expect(file.customTests.one[0].input).toBe('INSERT INTO t VALUES (1);');

		const { store: b, storage } = setup();
		expect(b.import(file)).toMatchObject({ customTests: 1 });
		expect(b.customTests('one')[0].input).toBe('INSERT INTO t VALUES (1);');
		expect(b.import(file)).toMatchObject({ customTests: 0 });

		b.reset();
		expect(b.customTests('one')).toEqual([]);
		const backupKey = Array.from({ length: storage.length }, (_, i) => storage.key(i)!).find((k) => k.includes(':backup:'))!;
		expect(JSON.parse(storage.getItem(backupKey)!).customTests.one).toHaveLength(1);
	});
});

describe('bookmarks (chunk 12i)', () => {
	it('toggle, list and survive a reload; subscribers hear each change', () => {
		const { store, storage } = setup();
		const calls = vi.fn();
		store.subscribe(calls);
		expect(store.isBookmarked('a')).toBe(false);
		expect(store.setBookmark('a', true)).toBe(true);
		expect(store.setBookmark('b', true)).toBe(true);
		expect(store.setBookmark('b', true)).toBe(true); // no change: not written again
		expect(store.setBookmark('b', false)).toBe(true);
		expect(calls).toHaveBeenCalledTimes(3);
		expect(store.bookmarks()).toEqual({ a: at(1) });
		// The removal is kept, dated, for merges.
		expect(JSON.parse(storage.getItem(BOOKMARKS_KEY)!)).toEqual({ a: { on: true, at: at(1) }, b: { on: false, at: at(3) } });
		const { store: again } = setup(storage);
		expect(again.isBookmarked('a')).toBe(true);
		expect(again.isBookmarked('b')).toBe(false);
	});

	it('another tab changing them is picked up', () => {
		const { store, storage, events } = setup();
		expect(store.isBookmarked('a')).toBe(false);
		storage.setItem(BOOKMARKS_KEY, JSON.stringify({ a: { on: true, at: at(9) } }));
		events.dispatchEvent(Object.assign(new Event('storage'), { key: BOOKMARKS_KEY, storageArea: storage }));
		expect(store.isBookmarked('a')).toBe(true);
	});

	it('a damaged blob reads as no bookmarks, and a full storage says so', () => {
		const storage = new MemoryStorage();
		storage.setItem(BOOKMARKS_KEY, '{nope');
		const { store } = setup(storage);
		expect(store.bookmarks()).toEqual({});
		storage.setItem = () => {
			throw new DOMException('full', 'QuotaExceededError');
		};
		expect(store.setBookmark('a', true)).toBe(false);
		expect(store.isBookmarked('a')).toBe(true); // for this page, at least
	});
});

describe('notes (chunk 12i)', () => {
	it('save, read back, list, clear (a cleared note stays as a dated empty one)', () => {
		const { store, storage } = setup();
		expect(store.note('a')).toBe('');
		expect(store.saveNote('a', 'remember: LEFT JOIN')).toBe(true);
		expect(store.saveNote('b', '')).toBe(true); // never written: nothing stored
		expect(storage.getItem(noteKey('b'))).toBeNull();
		expect(store.note('a')).toBe('remember: LEFT JOIN');
		expect(store.notedSlugs()).toEqual(['a']);
		expect(store.saveNote('a', '')).toBe(true);
		expect(store.note('a')).toBe('');
		expect(store.notedSlugs()).toEqual([]);
		expect(JSON.parse(storage.getItem(noteKey('a'))!)).toEqual({ text: '', savedAt: at(2) });
	});

	it('refuses a note over the cap', () => {
		const { store } = setup();
		expect(store.saveNote('a', 'x'.repeat(MAX_NOTE))).toBe(true);
		expect(store.saveNote('a', 'x'.repeat(MAX_NOTE + 1))).toBe(false);
		expect(store.note('a')).toHaveLength(MAX_NOTE);
	});
});

describe('bookmarks and notes: export, import, transfer, reset', () => {
	it('travel in a file and merge; a second import changes nothing', () => {
		const a = setup().store;
		a.setBookmark('one', true);
		a.setBookmark('two', true);
		a.setBookmark('two', false);
		a.saveNote('one', 'use DISTINCT ON');
		const file = JSON.parse(JSON.stringify(a.export()));
		expect(file.bookmarks).toEqual({ one: { on: true, at: at(1) }, two: { on: false, at: at(3) } });
		expect(file.notes).toEqual({ one: { text: 'use DISTINCT ON', savedAt: at(4) } });

		const b = setup().store;
		b.setBookmark('two', true); // at(1) here: older than a's removal
		expect(b.import(file)).toMatchObject({ bookmarks: 2, notes: 1 });
		expect(b.bookmarks()).toEqual({ one: at(1) });
		expect(b.note('one')).toBe('use DISTINCT ON');
		expect(b.import(file)).toMatchObject({ bookmarks: 0, notes: 0 });
	});

	it('a transfer link carries bookmarks but not notes', async () => {
		const a = setup().store;
		a.setBookmark('one', true);
		a.saveNote('one', 'private');
		const b = setup().store;
		const report = b.import(await decodeTransfer(await encodeTransfer(a.export())));
		expect(report).toMatchObject({ bookmarks: 1, notes: 0 });
		expect(b.isBookmarked('one')).toBe(true);
		expect(b.note('one')).toBe('');
	});

	it('reset erases both, keeping them in the backup', () => {
		const { store, storage } = setup();
		store.setBookmark('one', true);
		store.saveNote('one', 'mine');
		store.reset();
		expect(store.bookmarks()).toEqual({});
		expect(store.note('one')).toBe('');
		expect(storage.getItem(BOOKMARKS_KEY)).toBeNull();
		expect(storage.getItem(noteKey('one'))).toBeNull();
		const backupKey = Array.from({ length: storage.length }, (_, i) => storage.key(i)!).find((k) => k.includes(':backup:'))!;
		const backup = JSON.parse(storage.getItem(backupKey)!);
		expect(backup.bookmarks.one.on).toBe(true);
		expect(backup.notes.one.text).toBe('mine');
	});
});

describe('activity log (chunk 12j)', () => {
	const day = (n: number) => localDay(at(n));

	it('counts runs, submits and first solves on the local day', () => {
		const { store, storage } = setup();
		store.recordRun('a', 'x');
		store.recordRun('a', 'x');
		store.recordSubmit('a', 'x', 'wrong');
		store.recordSubmit('a', 'x', 'accepted');
		store.recordSubmit('a', 'x', 'accepted'); // already solved: a submit, not a solve
		store.recordSubmit('b', 'x', 'slow'); // right but too slow: not solved
		expect(store.activity()).toEqual({ [day(1)]: { runs: 2, submits: 4, solved: 1 } });
		expect(JSON.parse(storage.getItem(ACTIVITY_KEY)!)).toEqual(store.activity());
	});

	it('back-fills once from progress kept before the log existed, without counting twice', () => {
		const storage = new MemoryStorage();
		const old = setup(storage).store;
		old.recordSubmit('a', 'x', 'wrong'); // at(1)
		old.recordSubmit('a', 'x', 'accepted'); // at(2)
		old.recordRun('b', 'x'); // at(3)
		storage.removeItem(ACTIVITY_KEY); // as an older build would have left it

		let t = 100;
		const store = createLocalStore({ storage: () => storage, now: () => at(++t) });
		store.recordSubmit('b', 'x', 'accepted'); // the first write back-fills, then adds this
		const log = store.activity(); // at(1)…at(101) are seconds apart: one day in every zone
		expect(log).toEqual({ [day(1)]: { runs: 1, submits: 3, solved: 2 } });
		// A reload reads the stored log; no second back-fill.
		expect(createLocalStore({ storage: () => storage }).activity()).toEqual(log);
	});

	it('another tab’s activity shows on the next read', () => {
		const storage = new MemoryStorage();
		const a = setup(storage).store;
		const b = setup(storage).store;
		expect(b.activity()).toEqual({});
		expect(storage.getItem(ACTIVITY_KEY)).toBeNull(); // nothing found, nothing saved yet
		a.recordSubmit('x', 'x', 'wrong');
		expect(b.activity()).toEqual({ [day(1)]: { runs: 0, submits: 1, solved: 0 } });
	});

	it('merges on import by the larger count per day; a second import changes nothing', () => {
		const a = setup().store;
		a.recordSubmit('x', 'x', 'wrong');
		a.recordSubmit('x', 'x', 'wrong');
		const file = JSON.parse(JSON.stringify(a.export()));
		expect(file.activity).toEqual({ [day(1)]: { runs: 0, submits: 2, solved: 0 } });

		const b = setup().store;
		b.recordRun('y', 'x');
		b.recordSubmit('y', 'x', 'wrong');
		expect(b.import(file)).toMatchObject({ activityDays: 1 });
		expect(b.activity()).toEqual({ [day(1)]: { runs: 1, submits: 2, solved: 0 } });
		expect(b.import(file)).toMatchObject({ activityDays: 0 });
	});

	it('an older file without a log is back-filled from its history on import', () => {
		const a = setup().store;
		a.recordSubmit('x', 'x', 'accepted');
		const { activity: _drop, ...older } = JSON.parse(JSON.stringify(a.export()));
		const b = setup().store;
		expect(b.import(older)).toMatchObject({ activityDays: 1 });
		expect(b.activity()).toEqual({ [day(1)]: { runs: 0, submits: 1, solved: 1 } });
	});

	it('a transfer link carries the log', async () => {
		const a = setup().store;
		a.recordSubmit('x', 'x', 'wrong');
		a.recordSubmit('x', 'x', 'wrong');
		const b = setup().store;
		b.import(await decodeTransfer(await encodeTransfer(a.export())));
		expect(b.activity()).toEqual(a.activity());
	});

	it('reset empties it, keeping it in the backup', () => {
		const { store, storage } = setup();
		store.recordSubmit('x', 'x', 'accepted');
		store.reset();
		expect(store.activity()).toEqual({});
		const backupKey = Array.from({ length: storage.length }, (_, i) => storage.key(i)!).find((k) => k.includes(':backup:'))!;
		expect(JSON.parse(storage.getItem(backupKey)!).activity).toEqual({ [day(1)]: { runs: 0, submits: 1, solved: 1 } });
	});

	it('a damaged log reads as empty and the next event starts it again', () => {
		const { store, storage } = setup();
		storage.setItem(ACTIVITY_KEY, '{not json');
		expect(store.activity()).toEqual({});
		store.recordRun('x', 'x');
		expect(store.activity()).toEqual({ [day(1)]: { runs: 1, submits: 0, solved: 0 } });
	});
});

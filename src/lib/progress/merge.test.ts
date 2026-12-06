import { describe, expect, it } from 'vitest';
import {
	CUSTOM_TESTS_KEPT,
	ProgressFileError,
	SUBMISSIONS_KEPT,
	cleanCustomTests,
	cleanEntry,
	mergeCustomTests,
	mergeEntry,
	mergeSnapshot,
	mergeSubmissions,
	migrate,
	readProgressFile,
	readStored,
	type Migration,
	type Snapshot
} from './merge';
import type { ProblemProgress, Submission } from './types';

const at = (d: number) => new Date(Date.UTC(2026, 11, d)).toISOString();
const attempted = (d: number, runs = 1, submits = 0): ProblemProgress => ({
	status: 'attempted',
	lastAttemptAt: at(d),
	runs,
	submits
});
const solved = (first: number, last: number, code = 'SELECT 1'): ProblemProgress => ({
	status: 'solved',
	firstSolvedAt: at(first),
	lastAttemptAt: at(last),
	runs: 2,
	submits: 2,
	bestCode: code
});
const sub = (d: number, code = 'SELECT 1', verdict: Submission['verdict'] = 'wrong'): Submission => ({
	at: at(d),
	verdict,
	code,
	passed: 0,
	total: 3
});
const empty = (): Snapshot => ({ progress: {}, drafts: {}, submissions: {}, customTests: {} });

describe('merge rule (ARCHITECTURE §7)', () => {
	it('solved beats attempted, whichever side it is on', () => {
		expect(mergeEntry(attempted(9), solved(2, 2))!.status).toBe('solved');
		expect(mergeEntry(solved(2, 2), attempted(9))!.status).toBe('solved');
	});

	it('keeps the earliest firstSolvedAt and the latest lastAttemptAt', () => {
		const m = mergeEntry(solved(5, 6), solved(3, 4))!;
		expect(m.firstSolvedAt).toBe(at(3));
		expect(m.lastAttemptAt).toBe(at(6));
	});

	it('takes the max of each counter', () => {
		const m = mergeEntry(attempted(1, 7, 1), attempted(2, 3, 4))!;
		expect(m).toMatchObject({ runs: 7, submits: 4 });
	});

	it('takes best code from the side that attempted more recently, else whichever has one', () => {
		expect(mergeEntry(solved(1, 2, 'old'), solved(1, 5, 'new'))!.bestCode).toBe('new');
		expect(mergeEntry(solved(1, 5, 'new'), solved(1, 2, 'old'))!.bestCode).toBe('new');
		expect(mergeEntry(solved(1, 2, 'only'), attempted(9))!.bestCode).toBe('only');
	});

	it('is a no-op against itself and keeps a side that the other lacks', () => {
		const s = solved(1, 2);
		expect(mergeEntry(s, s)).toEqual(s);
		expect(mergeEntry(undefined, s)).toBe(s);
		expect(mergeEntry(s, undefined)).toBe(s);
	});

	it('is order-independent for everything but tie-breaks', () => {
		const a = { ...solved(4, 8, 'a'), runs: 9 };
		const b = { ...solved(2, 3, 'b'), submits: 5 };
		expect(mergeEntry(a, b)).toEqual(mergeEntry(b, a));
	});
});

describe('mergeSnapshot', () => {
	it('reports added, updated and unchanged problems and writes only what changed', () => {
		const local = { ...empty(), progress: { a: solved(1, 2), b: attempted(3) } };
		const incoming = {
			...empty(),
			progress: { a: solved(1, 2), b: solved(4, 4), c: attempted(5) }
		};
		const { next, report } = mergeSnapshot(local, incoming);
		expect(report).toMatchObject({ added: 1, updated: 1, unchanged: 1 });
		expect(Object.keys(next.progress).sort()).toEqual(['b', 'c']);
		expect(next.progress.b.status).toBe('solved');
	});

	it('never downgrades local progress', () => {
		const local = { ...empty(), progress: { a: solved(1, 9) } };
		const { next, report } = mergeSnapshot(local, { ...empty(), progress: { a: attempted(2) } });
		expect(report.unchanged).toBe(1);
		expect(next.progress).toEqual({});
	});

	it('keeps the newer draft', () => {
		const local = { ...empty(), drafts: { a: { code: 'mine', savedAt: at(5) }, b: { code: 'mine', savedAt: at(1) } } };
		const incoming = {
			...empty(),
			drafts: {
				a: { code: 'old', savedAt: at(2) },
				b: { code: 'newer', savedAt: at(3) },
				c: { code: 'new', savedAt: at(1) }
			}
		};
		const { next, report } = mergeSnapshot(local, incoming);
		expect(next.drafts).toEqual({ b: incoming.drafts.b, c: incoming.drafts.c });
		expect(report.drafts).toBe(2);
	});

	it('merges submission histories without duplicates', () => {
		const local = { ...empty(), submissions: { a: [sub(3), sub(1)] } };
		const incoming = { ...empty(), submissions: { a: [sub(2), sub(1)], b: [sub(4)] } };
		const { next, report } = mergeSnapshot(local, incoming);
		expect(next.submissions.a.map((s) => s.at)).toEqual([at(3), at(2), at(1)]);
		expect(report.submissions).toBe(2);
	});
});

describe('mergeSubmissions', () => {
	it(`keeps the newest ${SUBMISSIONS_KEPT} and counts only the ones it kept`, () => {
		const mine = Array.from({ length: SUBMISSIONS_KEPT }, (_, i) => sub(10 + i));
		const theirs = [sub(1), sub(30)];
		const r = mergeSubmissions(mine, theirs);
		expect(r.list).toHaveLength(SUBMISSIONS_KEPT);
		expect(r.list[0].at).toBe(at(30));
		expect(r.added).toBe(1); // day 1 was older than everything kept
	});

	it('treats the same time with different code as two submissions', () => {
		expect(mergeSubmissions([sub(1, 'a')], [sub(1, 'b')]).added).toBe(1);
	});
});

describe('cleanEntry', () => {
	it('passes a valid entry through untouched', () => {
		const e = solved(1, 2);
		expect(cleanEntry(e)).toEqual({ entry: e, lossy: false });
	});

	it('repairs bad fields and says so', () => {
		const r = cleanEntry({ status: 'weird', lastAttemptAt: 'never', runs: -1, submits: 2.5, bestCode: 7 });
		expect(r.lossy).toBe(true);
		expect(r.entry).toEqual({ status: 'attempted', lastAttemptAt: '', runs: 0, submits: 0 });
	});

	it('reads a missing status as solved when there is a solve time', () => {
		expect(cleanEntry({ firstSolvedAt: at(1), lastAttemptAt: at(1), runs: 0, submits: 1 }).entry?.status).toBe('solved');
	});

	it('drops what is not an object', () => {
		expect(cleanEntry('solved')).toEqual({ lossy: true });
	});
});

describe('migrate', () => {
	const chain: Record<number, Migration> = {
		// v1 → v2 renames `progress` to `problems`; v2 → v3 adds a field.
		1: ({ progress, ...rest }) => ({ ...rest, problems: progress }),
		2: (o) => ({ ...o, flag: true })
	};

	it('passes the current version through', () => {
		const m = migrate({ version: 1, progress: {} });
		expect(m).toEqual({ ok: true, data: { version: 1, progress: {} }, from: 1 });
	});

	it('runs every step in order and stamps each version', () => {
		const m = migrate({ version: 1, progress: { a: 1 } }, chain, 3);
		expect(m).toEqual({ ok: true, from: 1, data: { version: 3, problems: { a: 1 }, flag: true } });
	});

	it('refuses data from a newer build instead of guessing', () => {
		expect(migrate({ version: 4 }, chain, 3)).toEqual({ ok: false, reason: 'newer', version: 4 });
	});

	it('refuses unversioned data and gaps in the chain', () => {
		expect(migrate({ progress: {} })).toMatchObject({ ok: false, reason: 'unreadable' });
		expect(migrate({ version: 1 }, { 2: chain[2] }, 3)).toMatchObject({ ok: false, reason: 'unreadable' });
	});
});

describe('readStored', () => {
	const blob = (o: unknown) => JSON.stringify(o);

	it('reads a clean blob without asking for a backup', () => {
		const r = readStored(blob({ version: 1, progress: { a: solved(1, 2) } }));
		expect(r).toEqual({ progress: { a: solved(1, 2) }, backup: false });
	});

	it('starts empty on nothing stored', () => {
		expect(readStored(null)).toEqual({ progress: {}, backup: false });
	});

	it('asks for a backup of unreadable text', () => {
		expect(readStored('{not json')).toEqual({ progress: {}, backup: true });
		expect(readStored(blob([1, 2]))).toEqual({ progress: {}, backup: true });
	});

	it('asks for a backup when it repaired or dropped an entry, and keeps the rest', () => {
		const r = readStored(blob({ version: 1, progress: { a: solved(1, 2), 'Bad Slug': attempted(1), b: 5 } }));
		expect(r).toEqual({ progress: { a: solved(1, 2) }, backup: true });
	});

	it('salvages a newer build’s data and asks for a backup', () => {
		const r = readStored(blob({ version: 9, progress: { a: solved(1, 2) }, extra: 1 }));
		expect(r).toEqual({ progress: { a: solved(1, 2) }, backup: true });
	});

	it('asks for a backup after migrating', () => {
		const chain = { 1: (o: Record<string, unknown>) => o };
		const r = readStored(blob({ version: 1, progress: { a: attempted(1) } }), chain, 2);
		expect(r).toEqual({ progress: { a: attempted(1) }, backup: true });
	});
});

describe('readProgressFile', () => {
	const file = (o: object = {}) => ({
		app: 'sql-atlas',
		version: 1,
		exportedAt: at(1),
		progress: { a: solved(1, 2) },
		drafts: { a: { code: 'x', savedAt: at(2) } },
		submissions: { a: [sub(2)] },
		...o
	});

	it('reads a valid file', () => {
		expect(readProgressFile(file())).toEqual({
			progress: { a: solved(1, 2) },
			drafts: { a: { code: 'x', savedAt: at(2) } },
			submissions: { a: [sub(2)] },
			customTests: {}
		});
	});

	it('accepts a file without submissions (a transfer link)', () => {
		expect(readProgressFile(file({ submissions: undefined })).submissions).toEqual({});
	});

	it('rejects other apps, newer versions and garbage with a readable message', () => {
		for (const bad of [null, 'x', { app: 'other', version: 1 }, file({ version: 99 }), file({ version: 'one' })]) {
			expect(() => readProgressFile(bad)).toThrow(ProgressFileError);
		}
		expect(() => readProgressFile(file({ version: 99 }))).toThrow(/newer version/);
	});

	it('skips bad entries instead of rejecting the whole file', () => {
		const s = readProgressFile(
			file({
				progress: { a: solved(1, 2), '../etc': attempted(1) },
				drafts: { a: { code: 1 } },
				submissions: { a: [sub(2), { at: 'x' }] }
			})
		);
		expect(Object.keys(s.progress)).toEqual(['a']);
		expect(s.drafts).toEqual({});
		expect(s.submissions.a).toHaveLength(1);
	});
});

describe('custom tests', () => {
	const ct = (name: string, input: string, t: number) => ({ name, input, savedAt: at(t) });

	it('merge by name: new names are added, the newer copy of a shared name wins', () => {
		const r = mergeCustomTests([ct('A', 'a1', 2), ct('B', 'b1', 5)], [ct('A', 'a2', 3), ct('B', 'b0', 4), ct('C', 'c', 1)]);
		expect(r.list).toEqual([ct('A', 'a2', 3), ct('B', 'b1', 5), ct('C', 'c', 1)]);
		expect(r.taken).toBe(2);
		// Same text, newer time: nothing to take.
		expect(mergeCustomTests([ct('A', 'a', 1)], [ct('A', 'a', 9)]).taken).toBe(0);
	});

	it('keep at most CUSTOM_TESTS_KEPT per problem', () => {
		const many = Array.from({ length: CUSTOM_TESTS_KEPT + 3 }, (_, i) => ct(`T${i}`, 'x', 1));
		expect(mergeCustomTests([], many).list).toHaveLength(CUSTOM_TESTS_KEPT);
	});

	it('clean drops bad entries and repeats', () => {
		const r = cleanCustomTests([ct('A', 'x', 1), { name: '', input: 'x', savedAt: at(1) }, { name: 'B', input: 3 }, ct('A', 'y', 2)]);
		expect(r).toEqual({ list: [ct('A', 'y', 2)], lossy: true });
		expect(cleanCustomTests('nope')).toEqual({ list: [], lossy: true });
	});

	it('are read from a file and merged into a snapshot, reported separately', () => {
		const s = readProgressFile({
			app: 'sql-atlas',
			version: 1,
			exportedAt: at(1),
			progress: {},
			drafts: {},
			customTests: { a: [ct('Custom test', 'INSERT INTO t VALUES (1);', 2)], '../x': [ct('X', 'x', 1)], b: 'bad' }
		});
		expect(Object.keys(s.customTests)).toEqual(['a']);
		const { next, report } = mergeSnapshot(empty(), s);
		expect(next.customTests.a).toHaveLength(1);
		expect(report.customTests).toBe(1);
		expect(mergeSnapshot({ ...empty(), customTests: s.customTests }, s).report.customTests).toBe(0);
	});
});

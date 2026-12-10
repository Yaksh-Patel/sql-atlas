import { afterEach, describe, expect, it } from 'vitest';
import {
	addDays,
	backfillActivity,
	cleanActivity,
	cleanDay,
	daysBetween,
	isDayKey,
	localDay,
	mergeDay,
	weekday
} from './activity';
import type { ProblemProgress, Submission } from './types';

const TZ = process.env.TZ;
/** Node re-reads TZ when it changes, so a test can move the browser to another timezone. */
const inZone = (tz: string) => (process.env.TZ = tz);
afterEach(() => {
	if (TZ === undefined) delete process.env.TZ;
	else process.env.TZ = TZ;
});

describe('day keys', () => {
	it('localDay is the date on the local clock, not in UTC', () => {
		const lateUtc = '2026-12-10T20:00:00.000Z';
		inZone('UTC');
		expect(localDay(lateUtc)).toBe('2026-12-10');
		inZone('Asia/Kolkata'); // 01:30 the next morning
		expect(localDay(lateUtc)).toBe('2026-12-11');
		inZone('America/Los_Angeles'); // 12:00 the same day
		expect(localDay(lateUtc)).toBe('2026-12-10');
		expect(localDay('not a time')).toBe('');
	});

	it('DST days are one day each, both ways', () => {
		inZone('America/New_York');
		// 8 March 2026: clocks jump 02:00 → 03:00 (a 23-hour day).
		expect(localDay(new Date(2026, 2, 8, 0, 30))).toBe('2026-03-08');
		expect(localDay(new Date(2026, 2, 8, 23, 30))).toBe('2026-03-08');
		expect(localDay(new Date(2026, 2, 9, 0, 10))).toBe('2026-03-09');
		// 1 November 2026: 02:00 → 01:00 (a 25-hour day).
		expect(localDay(new Date(2026, 10, 1, 23, 59))).toBe('2026-11-01');
		expect(addDays('2026-03-07', 1)).toBe('2026-03-08');
		expect(addDays('2026-03-08', 1)).toBe('2026-03-09');
		expect(addDays('2026-11-01', 1)).toBe('2026-11-02');
		expect(daysBetween('2026-03-01', '2026-03-31')).toBe(30);
		expect(daysBetween('2026-10-25', '2026-11-08')).toBe(14);
	});

	it('arithmetic crosses months, years and leap days', () => {
		expect(addDays('2026-01-31', 1)).toBe('2026-02-01');
		expect(addDays('2026-12-31', 1)).toBe('2027-01-01');
		expect(addDays('2027-01-01', -1)).toBe('2026-12-31');
		expect(addDays('2028-02-28', 1)).toBe('2028-02-29');
		expect(addDays('2026-02-28', 1)).toBe('2026-03-01');
		expect(daysBetween('2026-12-10', '2025-12-10')).toBe(-365);
		expect(weekday('2026-12-07')).toBe(0); // Monday
		expect(weekday('2026-12-13')).toBe(6); // Sunday
	});

	it('only real dates are keys', () => {
		for (const k of ['2026-12-10', '2028-02-29']) expect(isDayKey(k)).toBe(true);
		for (const k of ['2026-02-30', '2026-13-01', '2026-1-01', '20261210', 'x', '2026-12-10T00:00'])
			expect(isDayKey(k)).toBe(false);
	});
});

describe('cleaning', () => {
	it('keeps good days, drops damaged and empty ones', () => {
		expect(cleanDay({ submits: 2 })).toEqual({ runs: 0, submits: 2, solved: 0 });
		expect(cleanDay({ runs: -1, submits: 2 })).toBeUndefined();
		expect(cleanDay({ runs: 0 })).toBeUndefined();
		expect(cleanDay('x')).toBeUndefined();
		expect(
			cleanActivity({
				'2026-12-10': { runs: 1, submits: 2, solved: 1 },
				'2026-02-30': { submits: 1 },
				bad: { submits: 1 },
				'2026-12-09': { submits: 1.5 },
				'2026-12-08': {}
			})
		).toEqual({ '2026-12-10': { runs: 1, submits: 2, solved: 1 } });
		expect(cleanActivity(null)).toEqual({});
		expect(cleanActivity([1])).toEqual({});
	});
});

describe('back-fill', () => {
	const sub = (at: string, verdict: Submission['verdict'] = 'wrong'): Submission => ({
		at,
		verdict,
		code: 'x',
		passed: 0,
		total: 3
	});
	it('dates kept submissions, first solves and a last Run', () => {
		inZone('UTC');
		const progress: Record<string, ProblemProgress> = {
			// Solved on the 2nd (its accepted submission still kept), then a Run on the 5th.
			a: {
				status: 'solved',
				firstSolvedAt: '2026-12-02T10:00:00.000Z',
				lastAttemptAt: '2026-12-05T10:00:00.000Z',
				runs: 4,
				submits: 2
			},
			// Solved on the 3rd, and that was the last thing done; history not kept (a transfer link).
			b: {
				status: 'solved',
				firstSolvedAt: '2026-12-03T10:00:00.000Z',
				lastAttemptAt: '2026-12-03T10:00:00.000Z',
				runs: 0,
				submits: 1
			},
			// Only ever run.
			c: { status: 'attempted', lastAttemptAt: '2026-12-04T10:00:00.000Z', runs: 7, submits: 0 }
		};
		const submissions = {
			a: [sub('2026-12-02T10:00:00.000Z', 'accepted'), sub('2026-12-01T09:00:00.000Z')]
		};
		expect(backfillActivity({ progress, submissions })).toEqual({
			'2026-12-01': { runs: 0, submits: 1, solved: 0 },
			'2026-12-02': { runs: 0, submits: 1, solved: 1 },
			'2026-12-03': { runs: 0, submits: 1, solved: 1 },
			'2026-12-04': { runs: 1, submits: 0, solved: 0 },
			'2026-12-05': { runs: 1, submits: 0, solved: 0 }
		});
		expect(backfillActivity({ progress: {}, submissions: {} })).toEqual({});
	});

	it('uses the local date of each event', () => {
		inZone('Asia/Kolkata');
		const s = backfillActivity({ progress: {}, submissions: { a: [sub('2026-12-10T20:00:00.000Z')] } });
		expect(Object.keys(s)).toEqual(['2026-12-11']);
	});
});

describe('merge', () => {
	it('takes the larger of each count', () => {
		const a = { runs: 5, submits: 1, solved: 0 };
		const b = { runs: 2, submits: 3, solved: 1 };
		expect(mergeDay(a, b)).toEqual({ runs: 5, submits: 3, solved: 1 });
		expect(mergeDay(b, a)).toEqual(mergeDay(a, b));
		expect(mergeDay(undefined, b)).toEqual(b);
	});
});

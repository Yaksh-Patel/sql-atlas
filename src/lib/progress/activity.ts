/**
 * The per-day activity log (chunk 12j): pure rules, no storage. Days are keyed on the browser's
 * **local** calendar date ("2026-12-10"), the day the visitor saw on their clock. Date
 * arithmetic on keys is done in UTC, which has no DST, so a 23- or 25-hour day is still one day.
 */
import type { DayActivity, ProblemProgress, Submission } from './types';

const DAY_KEY = /^(\d{4})-(\d{2})-(\d{2})$/;
const MS_DAY = 86_400_000;

const pad = (n: number, w = 2) => String(n).padStart(w, '0');

/** The local calendar date of a moment, as a day key. '' for a timestamp that doesn't parse. */
export function localDay(at: Date | string): string {
	const d = typeof at === 'string' ? new Date(at) : at;
	if (Number.isNaN(d.getTime())) return '';
	return `${pad(d.getFullYear(), 4)}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

/** Midnight UTC of a day key, for arithmetic (NaN when the key isn't a real date). */
export function dayMs(key: string): number {
	const m = DAY_KEY.exec(key);
	if (!m) return NaN;
	const [y, mo, d] = [Number(m[1]), Number(m[2]), Number(m[3])];
	const t = Date.UTC(y, mo - 1, d);
	const back = new Date(t);
	// Rejects 2026-02-30 and the like, which Date.UTC would roll into March.
	return back.getUTCFullYear() === y && back.getUTCMonth() === mo - 1 && back.getUTCDate() === d ? t : NaN;
}

export const isDayKey = (key: string) => !Number.isNaN(dayMs(key));

const keyOf = (t: number) => {
	const d = new Date(t);
	return `${pad(d.getUTCFullYear(), 4)}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())}`;
};

/** The day `n` days after `key` (before it when negative). */
export const addDays = (key: string, n: number) => keyOf(dayMs(key) + n * MS_DAY);

/** Whole days from `a` to `b` (positive when `b` is later). */
export const daysBetween = (a: string, b: string) => Math.round((dayMs(b) - dayMs(a)) / MS_DAY);

/** 0 = Monday … 6 = Sunday. */
export const weekday = (key: string) => (new Date(dayMs(key)).getUTCDay() + 6) % 7;

const isCount = (v: unknown): v is number => Number.isSafeInteger(v) && (v as number) >= 0;
const isObj = (v: unknown): v is Record<string, unknown> =>
	typeof v === 'object' && v !== null && !Array.isArray(v);

export const emptyDay = (): DayActivity => ({ runs: 0, submits: 0, solved: 0 });
const isEmpty = (d: DayActivity) => !d.runs && !d.submits && !d.solved;

/** One day's counts; a missing count reads as 0, a bad one drops the day. */
export function cleanDay(v: unknown): DayActivity | undefined {
	if (!isObj(v)) return undefined;
	const out = emptyDay();
	for (const k of ['runs', 'submits', 'solved'] as const) {
		if (v[k] === undefined) continue;
		if (!isCount(v[k])) return undefined;
		out[k] = v[k];
	}
	return isEmpty(out) ? undefined : out;
}

/** A stored or imported log; damaged days and empty days are dropped. */
export function cleanActivity(v: unknown): Record<string, DayActivity> {
	const out: Record<string, DayActivity> = {};
	if (!isObj(v)) return out;
	for (const [day, x] of Object.entries(v)) {
		if (!isDayKey(day)) continue;
		const c = cleanDay(x);
		if (c) out[day] = c;
	}
	return out;
}

/**
 * A log rebuilt from what progress already holds, for data recorded before the log existed (and
 * for imported files that lack one): each kept submission on its day, each first solve, and the
 * last attempt when it wasn't a kept submission (it was a Run). Counts past the 20 submissions
 * kept per problem can't be dated, so they're left out.
 */
export function backfillActivity(s: {
	progress: Record<string, ProblemProgress>;
	submissions: Record<string, Submission[]>;
}): Record<string, DayActivity> {
	const out: Record<string, DayActivity> = {};
	const bump = (at: string, k: keyof DayActivity) => {
		const day = localDay(at);
		if (day) (out[day] ??= emptyDay())[k]++;
	};
	for (const slug of new Set([...Object.keys(s.progress), ...Object.keys(s.submissions)])) {
		const subs = s.submissions[slug] ?? [];
		const times = new Set(subs.map((x) => x.at));
		for (const x of subs) bump(x.at, 'submits');
		const p = s.progress[slug];
		if (!p) continue;
		if (p.firstSolvedAt) {
			bump(p.firstSolvedAt, 'solved');
			// The accepted submission happened then, even if it's no longer in the kept history.
			if (!times.has(p.firstSolvedAt)) bump(p.firstSolvedAt, 'submits');
		}
		if (p.lastAttemptAt && !times.has(p.lastAttemptAt) && p.lastAttemptAt !== p.firstSolvedAt)
			bump(p.lastAttemptAt, 'runs');
	}
	return out;
}

/** Per day, the larger of each count (ties and equal days keep `a`). Symmetric. */
export function mergeDay(a: DayActivity | undefined, b: DayActivity): DayActivity {
	if (!a) return { ...b };
	return {
		runs: Math.max(a.runs, b.runs),
		submits: Math.max(a.submits, b.submits),
		solved: Math.max(a.solved, b.solved)
	};
}

export const sameDay = (a: DayActivity, b: DayActivity) =>
	a.runs === b.runs && a.submits === b.submits && a.solved === b.solved;

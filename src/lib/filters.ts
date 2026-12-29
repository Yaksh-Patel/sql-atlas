/**
 * Problem list filters (PRODUCT.md → Problem list). Pure functions only: the page keeps the
 * state in the URL query and calls these. AND across filters, OR within one, except the
 * category filter in "all" mode, where a problem must have every picked category, and
 * Bookmarked and Has a note: they sit in the Status group (and the `status` query parameter) but
 * narrow the other statuses, so "Not started + Bookmarked" is the bookmarks not started yet.
 */
import type { Difficulty, ProblemIndex, ProblemMeta } from './problems/types';
import type { ProblemProgress } from './progress/types';

export type Status = 'todo' | 'attempted' | 'solved';
export type CatMode = 'any' | 'all';
export type SortKey = 'default' | 'difficulty' | 'title' | 'recent';

export const STATUSES: { slug: Status; label: string }[] = [
	{ slug: 'todo', label: 'Not started' },
	{ slug: 'attempted', label: 'Attempted' },
	{ slug: 'solved', label: 'Solved' }
];

/** The Status filter's extra option (chunk 12i): only bookmarked problems. */
export const BOOKMARKED = 'bookmarked';
export const BOOKMARKED_LABEL = 'Bookmarked';
/** And its other one: only problems with a note. */
export const NOTED = 'noted';
export const NOTED_LABEL = 'Has a note';

export const SORTS: { slug: SortKey; label: string }[] = [
	{ slug: 'default', label: 'Default (#)' },
	{ slug: 'difficulty', label: 'Difficulty' },
	{ slug: 'title', label: 'Title' },
	{ slug: 'recent', label: 'Recently attempted' }
];

export interface FilterState {
	difficulty: Difficulty[];
	cats: string[];
	catMode: CatMode;
	domains: string[];
	status: Status[];
	/** Only bookmarked problems (written into the `status` parameter as `bookmarked`). */
	bookmarked: boolean;
	/** Only problems with a note (`noted` in the `status` parameter). */
	noted: boolean;
	q: string;
	sort: SortKey;
}

export const EMPTY_FILTERS: FilterState = {
	difficulty: [],
	cats: [],
	catMode: 'any',
	domains: [],
	status: [],
	bookmarked: false,
	noted: false,
	q: '',
	sort: 'default'
};

/** The facets that the counts are computed for. */
export type Facet = 'difficulty' | 'cats' | 'domains' | 'status';

export type ProgressMap = Readonly<Record<string, ProblemProgress>>;
/** Bookmarked slugs, or slugs with a note. */
export type Marks = ReadonlySet<string>;
const NO_MARKS: Marks = new Set();

const DIFF_ORDER: Record<Difficulty, number> = { easy: 0, medium: 1, hard: 2 };

export function statusOf(slug: string, progress: ProgressMap): Status {
	return progress[slug]?.status ?? 'todo';
}

// ---- URL query ----------------------------------------------------------------------------

/** Query parameter names. Short, because filtered links get shared. */
const P = {
	difficulty: 'difficulty',
	cats: 'cat',
	catMode: 'match',
	domains: 'domain',
	status: 'status',
	q: 'q',
	sort: 'sort'
} as const;

/**
 * Reads filters from a query string. Unknown values are dropped (an old link naming a renamed
 * category still opens), duplicates removed, and lists put in taxonomy order so that two links
 * for the same view look the same.
 */
export function parseQuery(params: Pick<URLSearchParams, 'get'>, index: ProblemIndex): FilterState {
	const list = <T extends string>(name: string, allowed: readonly T[]): T[] => {
		const picked = new Set(
			(params.get(name) ?? '')
				.split(',')
				.map((s) => s.trim().toLowerCase())
				.filter(Boolean)
		);
		return allowed.filter((a) => picked.has(a));
	};
	const mode = params.get(P.catMode);
	const sort = params.get(P.sort) as SortKey | null;
	return {
		difficulty: list(
			P.difficulty,
			index.difficulties.map((d) => d.slug as Difficulty)
		),
		cats: list(
			P.cats,
			index.categories.map((c) => c.slug)
		),
		catMode: mode === 'all' ? 'all' : 'any',
		domains: list(
			P.domains,
			index.domains.map((d) => d.slug)
		),
		status: list(
			P.status,
			STATUSES.map((s) => s.slug)
		),
		bookmarked: list(P.status, [BOOKMARKED]).length > 0,
		noted: list(P.status, [NOTED]).length > 0,
		q: (params.get(P.q) ?? '').trim().slice(0, 200),
		sort: sort && SORTS.some((s) => s.slug === sort) ? sort : 'default'
	};
}

/** The canonical query string for a state, without the leading `?`. Defaults are left out. */
export function toQuery(state: FilterState): string {
	const parts: string[] = [];
	const add = (name: string, value: string) =>
		parts.push(`${name}=${encodeURIComponent(value).replace(/%2C/gi, ',')}`);
	if (state.q.trim()) add(P.q, state.q.trim());
	if (state.difficulty.length) add(P.difficulty, state.difficulty.join(','));
	if (state.cats.length) add(P.cats, state.cats.join(','));
	// "all" with fewer than two categories means the same as "any": keep the link short.
	if (state.catMode === 'all' && state.cats.length > 1) add(P.catMode, 'all');
	if (state.domains.length) add(P.domains, state.domains.join(','));
	const status = [
		...state.status,
		...(state.bookmarked ? [BOOKMARKED] : []),
		...(state.noted ? [NOTED] : [])
	];
	if (status.length) add(P.status, status.join(','));
	if (state.sort !== 'default') add(P.sort, state.sort);
	return parts.join('&');
}

export function isFiltered(state: FilterState): boolean {
	return (
		state.difficulty.length > 0 ||
		state.cats.length > 0 ||
		state.domains.length > 0 ||
		state.status.length > 0 ||
		state.bookmarked ||
		state.noted ||
		state.q.trim() !== ''
	);
}

/** Adds or removes one value of a list facet; keeps taxonomy order via `order`. */
export function toggle<T extends string>(list: readonly T[], value: T, order: readonly T[]): T[] {
	const set = new Set(list);
	if (set.has(value)) set.delete(value);
	else set.add(value);
	return order.filter((o) => set.has(o));
}

// ---- Matching -----------------------------------------------------------------------------

/** Lower-case text a search term can match: title, slug, number (4 and 0004), category names. */
function haystack(p: ProblemMeta, catLabels: ReadonlyMap<string, string>): string {
	const cats = p.categories.map((c) => `${c} ${catLabels.get(c) ?? ''}`).join(' ');
	return `${p.title} ${p.slug} ${p.id} ${String(p.id).padStart(4, '0')} ${cats}`.toLowerCase();
}

/** Every whitespace-separated term must appear somewhere (`#12` matches number 12 too). */
export function matchesSearch(
	p: ProblemMeta,
	q: string,
	catLabels: ReadonlyMap<string, string>
): boolean {
	const terms = q
		.toLowerCase()
		.split(/\s+/)
		.map((t) => t.replace(/^#/, ''))
		.filter(Boolean);
	if (terms.length === 0) return true;
	const text = haystack(p, catLabels);
	return terms.every((t) => text.includes(t));
}

function matches(
	p: ProblemMeta,
	s: FilterState,
	progress: ProgressMap,
	catLabels: ReadonlyMap<string, string>,
	marks: Marks,
	notes: Marks,
	skip?: Facet
): boolean {
	if (skip !== 'difficulty' && s.difficulty.length && !s.difficulty.includes(p.difficulty))
		return false;
	if (skip !== 'cats' && s.cats.length) {
		const ok =
			s.catMode === 'all'
				? s.cats.every((c) => p.categories.includes(c))
				: s.cats.some((c) => p.categories.includes(c));
		if (!ok) return false;
	}
	if (skip !== 'domains' && s.domains.length && !s.domains.includes(p.domain)) return false;
	if (skip !== 'status' && s.status.length && !s.status.includes(statusOf(p.slug, progress)))
		return false;
	if (s.bookmarked && !marks.has(p.slug)) return false;
	if (s.noted && !notes.has(p.slug)) return false;
	return matchesSearch(p, s.q, catLabels);
}

export function labelMap(index: ProblemIndex): Map<string, string> {
	return new Map(index.categories.map((c) => [c.slug, c.label]));
}

/** The problems that pass every filter, sorted. */
export function applyFilters(
	problems: readonly ProblemMeta[],
	state: FilterState,
	progress: ProgressMap,
	catLabels: ReadonlyMap<string, string>,
	marks: Marks = NO_MARKS,
	notes: Marks = NO_MARKS
): ProblemMeta[] {
	return sortProblems(
		problems.filter((p) => matches(p, state, progress, catLabels, marks, notes)),
		state.sort,
		progress
	);
}

export function sortProblems(
	problems: readonly ProblemMeta[],
	sort: SortKey,
	progress: ProgressMap
): ProblemMeta[] {
	const byId = (a: ProblemMeta, b: ProblemMeta) => a.id - b.id;
	const out = [...problems];
	switch (sort) {
		case 'difficulty':
			return out.sort((a, b) => DIFF_ORDER[a.difficulty] - DIFF_ORDER[b.difficulty] || byId(a, b));
		case 'title':
			return out.sort(
				(a, b) => a.title.localeCompare(b.title, 'en', { sensitivity: 'base' }) || byId(a, b)
			);
		case 'recent': {
			// Most recent attempt first; problems never attempted keep # order at the end.
			const at = (p: ProblemMeta) => progress[p.slug]?.lastAttemptAt ?? '';
			return out.sort((a, b) => (at(b) > at(a) ? 1 : at(b) < at(a) ? -1 : byId(a, b)));
		}
		default:
			return out.sort(byId);
	}
}

/**
 * How many problems each option of a facet would leave if picked, given every other filter.
 *
 * - Difficulty, domain, status and categories in "any" mode are OR filters, so an option's
 *   count ignores the facet's own picks: the problems this option alone contributes.
 * - Categories in "all" mode narrow with every pick, so an option's count is the problems
 *   that have the picked categories *and* this one. A picked option counts the current view.
 */
export function facetCounts(
	facet: Facet,
	options: readonly string[],
	problems: readonly ProblemMeta[],
	state: FilterState,
	progress: ProgressMap,
	catLabels: ReadonlyMap<string, string>,
	marks: Marks = NO_MARKS,
	notes: Marks = NO_MARKS
): Record<string, number> {
	const counts: Record<string, number> = Object.fromEntries(options.map((o) => [o, 0]));
	const conjunctive = facet === 'cats' && state.catMode === 'all';
	const base = problems.filter((p) =>
		matches(p, state, progress, catLabels, marks, notes, conjunctive ? undefined : facet)
	);
	if (conjunctive) {
		// `base` already has every picked category; add one more.
		for (const p of base) for (const c of p.categories) if (c in counts) counts[c]++;
		return counts;
	}
	for (const p of base) {
		const values: string[] =
			facet === 'difficulty'
				? [p.difficulty]
				: facet === 'domains'
					? [p.domain]
					: facet === 'status'
						? [statusOf(p.slug, progress)]
						: p.categories;
		for (const v of values) if (v in counts) counts[v]++;
	}
	return counts;
}

/**
 * How many problems Bookmarked would leave if picked, given every other filter (it narrows, so
 * the status picks and Has a note count too).
 */
export function bookmarkedCount(
	problems: readonly ProblemMeta[],
	state: FilterState,
	progress: ProgressMap,
	catLabels: ReadonlyMap<string, string>,
	marks: Marks,
	notes: Marks = NO_MARKS
): number {
	return applyFilters(problems, { ...state, bookmarked: true }, progress, catLabels, marks, notes).length;
}

/** The same for Has a note. */
export function notedCount(
	problems: readonly ProblemMeta[],
	state: FilterState,
	progress: ProgressMap,
	catLabels: ReadonlyMap<string, string>,
	marks: Marks,
	notes: Marks
): number {
	return applyFilters(problems, { ...state, noted: true }, progress, catLabels, marks, notes).length;
}

/**
 * A random problem from the filtered list, preferring ones not yet solved. `rand` returns a
 * number in [0, 1), like Math.random (tests pass a fixed one).
 */
export function pickRandom(
	problems: readonly ProblemMeta[],
	progress: ProgressMap,
	rand: () => number = Math.random
): ProblemMeta | undefined {
	const unsolved = problems.filter((p) => statusOf(p.slug, progress) !== 'solved');
	const from = unsolved.length ? unsolved : problems;
	if (from.length === 0) return undefined;
	return from[Math.min(from.length - 1, Math.floor(rand() * from.length))];
}

/** Solved counts for the summary bar: overall and per difficulty. */
export function solvedSummary(
	problems: readonly ProblemMeta[],
	progress: ProgressMap
): { solved: number; total: number; byDifficulty: Record<Difficulty, { solved: number; total: number }> } {
	const byDifficulty = {
		easy: { solved: 0, total: 0 },
		medium: { solved: 0, total: 0 },
		hard: { solved: 0, total: 0 }
	};
	let solved = 0;
	for (const p of problems) {
		const d = byDifficulty[p.difficulty];
		d.total++;
		if (statusOf(p.slug, progress) === 'solved') {
			d.solved++;
			solved++;
		}
	}
	return { solved, total: problems.length, byDifficulty };
}

/**
 * The empty list's joke (chunk 21b, in the 404's voice): the filters as the query that found
 * nothing, e.g. `SELECT id, title FROM problems WHERE title ILIKE '%zzz%';` and then "(0 rows)".
 * Slugs as the URL has them; one condition per line after the first.
 */
export function emptyQuery(state: FilterState): string {
	const lit = (v: string) => `'${v.replace(/'/g, "''")}'`;
	const oneOf = (col: string, vs: readonly string[]) =>
		vs.length === 1 ? `${col} = ${lit(vs[0])}` : `${col} IN (${vs.map(lit).join(', ')})`;
	const where: string[] = [];
	if (state.difficulty.length) where.push(oneOf('difficulty', state.difficulty));
	if (state.cats.length) {
		const arr = `ARRAY[${state.cats.map(lit).join(', ')}]`;
		where.push(
			state.cats.length === 1
				? `${lit(state.cats[0])} = ANY(categories)`
				: `categories ${state.catMode === 'all' ? '@>' : '&&'} ${arr}`
		);
	}
	if (state.domains.length) where.push(oneOf('domain', state.domains));
	if (state.status.length) where.push(oneOf('status', state.status));
	if (state.bookmarked) where.push('bookmarked');
	if (state.noted) where.push('has_note');
	const q = state.q.trim();
	if (q) where.push(`title ILIKE ${lit(`%${q}%`)}`);
	const head = 'SELECT id, title FROM problems';
	return where.length ? `${head}\nWHERE ${where.join('\n  AND ')};` : `${head};`;
}

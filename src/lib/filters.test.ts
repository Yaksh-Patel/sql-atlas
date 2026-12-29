import { describe, expect, it } from 'vitest';
import {
	EMPTY_FILTERS,
	applyFilters,
	bookmarkedCount,
	notedCount,
	emptyQuery,
	facetCounts,
	isFiltered,
	labelMap,
	matchesSearch,
	parseQuery,
	pickRandom,
	solvedSummary,
	toQuery,
	toggle,
	type FilterState,
	type ProgressMap
} from './filters';
import type { Difficulty, ProblemIndex, ProblemMeta } from './problems/types';

function meta(
	id: number,
	title: string,
	difficulty: Difficulty,
	categories: string[],
	domain = 'e-commerce'
): ProblemMeta {
	return {
		id,
		slug: title.toLowerCase().replace(/[^a-z0-9]+/g, '-'),
		title,
		difficulty,
		categories,
		domain,
		ordered: false,
		compareColumnNames: false,
		hints: [],
		added: '2026-12-05',
		testCount: 5
	};
}

const problems: ProblemMeta[] = [
	meta(1, 'Delivered revenue', 'easy', ['filtering', 'aggregation', 'nulls']),
	meta(2, 'Top two products', 'medium', ['joins', 'window-functions', 'ranking']),
	meta(3, 'Longest streak', 'hard', ['gaps-islands', 'window-functions', 'dates'], 'product-analytics'),
	meta(4, 'Customers who never ordered', 'easy', ['joins', 'anti-joins'], 'e-commerce'),
	meta(5, 'Payroll by department', 'medium', ['joins', 'aggregation'], 'hr'),
	meta(6, 'Account balance gaps', 'hard', ['joins', 'lag-lead', 'dates'], 'finance'),
	meta(12, 'Monthly retention', 'hard', ['cohorts', 'dates', 'ctes'], 'product-analytics')
];

const index: ProblemIndex = {
	dataVersion: 1,
	engine: 'test',
	difficulties: [
		{ slug: 'easy', label: 'Easy', minTests: 5 },
		{ slug: 'medium', label: 'Medium', minTests: 7 },
		{ slug: 'hard', label: 'Hard', minTests: 8 }
	],
	categories: [
		'filtering',
		'aggregation',
		'joins',
		'anti-joins',
		'ctes',
		'window-functions',
		'ranking',
		'lag-lead',
		'nulls',
		'dates',
		'gaps-islands',
		'cohorts'
	].map((slug) => ({ slug, label: slug === 'joins' ? 'Joins' : `Label ${slug}` })),
	domains: ['e-commerce', 'product-analytics', 'finance', 'hr'].map((slug) => ({
		slug,
		label: slug
	})),
	problems,
	plans: []
};

const labels = labelMap(index);
const none: ProgressMap = {};
const at = (day: number) => `2026-12-${String(day).padStart(2, '0')}T10:00:00.000Z`;
const progress: ProgressMap = {
	'top-two-products': { status: 'solved', firstSolvedAt: at(2), lastAttemptAt: at(2), runs: 3, submits: 1 },
	'longest-streak': { status: 'attempted', lastAttemptAt: at(4), runs: 1, submits: 1 },
	'delivered-revenue': { status: 'attempted', lastAttemptAt: at(3), runs: 1, submits: 0 }
};

const state = (patch: Partial<FilterState>): FilterState => ({ ...EMPTY_FILTERS, ...patch });
const ids = (list: ProblemMeta[]) => list.map((p) => p.id);
const run = (patch: Partial<FilterState>, prog: ProgressMap = none) =>
	ids(applyFilters(problems, state(patch), prog, labels));

describe('applyFilters', () => {
	it('returns everything in # order with no filters', () => {
		expect(run({})).toEqual([1, 2, 3, 4, 5, 6, 12]);
	});

	it('ORs within difficulty', () => {
		expect(run({ difficulty: ['medium', 'hard'] })).toEqual([2, 3, 5, 6, 12]);
	});

	it('ANDs difficulty with categories: Medium + Hard + Joins', () => {
		expect(run({ difficulty: ['medium', 'hard'], cats: ['joins'] })).toEqual([2, 5, 6]);
	});

	it('categories in any mode OR, in all mode AND', () => {
		expect(run({ cats: ['joins', 'dates'] })).toEqual([2, 3, 4, 5, 6, 12]);
		expect(run({ cats: ['joins', 'dates'], catMode: 'all' })).toEqual([6]);
	});

	it('all mode with one category is the same as any', () => {
		expect(run({ cats: ['dates'], catMode: 'all' })).toEqual(run({ cats: ['dates'] }));
	});

	it('filters by domain and ANDs it with the rest', () => {
		expect(run({ domains: ['product-analytics', 'finance'] })).toEqual([3, 6, 12]);
		expect(run({ domains: ['product-analytics', 'finance'], cats: ['joins'] })).toEqual([6]);
	});

	it('filters by status, with no progress meaning not started', () => {
		expect(run({ status: ['todo'] })).toEqual([1, 2, 3, 4, 5, 6, 12]);
		expect(run({ status: ['solved'] })).toEqual([]);
		expect(run({ status: ['solved'] }, progress)).toEqual([2]);
		expect(run({ status: ['attempted', 'solved'] }, progress)).toEqual([1, 2, 3]);
		expect(run({ status: ['todo'] }, progress)).toEqual([4, 5, 6, 12]);
	});

	it('combines every filter at once', () => {
		expect(
			run(
				{
					difficulty: ['hard'],
					cats: ['dates', 'window-functions'],
					catMode: 'all',
					domains: ['product-analytics'],
					status: ['attempted'],
					q: 'streak'
				},
				progress
			)
		).toEqual([3]);
	});

	it('returns an empty list when nothing matches', () => {
		expect(run({ difficulty: ['easy'], cats: ['cohorts'] })).toEqual([]);
	});
});

describe('search', () => {
	const hit = (q: string) => run({ q });

	it('matches title words, case-insensitive, every term required', () => {
		expect(hit('NEVER')).toEqual([4]);
		expect(hit('customers ordered')).toEqual([4]);
		expect(hit('customers revenue')).toEqual([]);
	});

	it('matches the slug and category slugs or labels', () => {
		expect(hit('who-never')).toEqual([4]);
		expect(hit('lag-lead')).toEqual([6]);
		expect(hit('Joins')).toEqual([2, 4, 5, 6]);
	});

	it('matches the number with or without padding and #', () => {
		expect(hit('0012')).toEqual([12]);
		expect(hit('#12')).toEqual([12]);
		expect(hit('#0004')).toEqual([4]);
	});

	it('ignores surrounding whitespace', () => {
		expect(matchesSearch(problems[0], '   ', labels)).toBe(true);
	});
});

describe('sort', () => {
	it('sorts by difficulty, then #', () => {
		expect(run({ sort: 'difficulty' })).toEqual([1, 4, 2, 5, 3, 6, 12]);
	});

	it('sorts by title', () => {
		expect(run({ sort: 'title' })).toEqual([6, 4, 1, 3, 12, 5, 2]);
	});

	it('sorts by most recent attempt; untouched problems last in # order', () => {
		expect(run({ sort: 'recent' }, progress)).toEqual([3, 1, 2, 4, 5, 6, 12]);
	});

	it('sorts after filtering', () => {
		expect(run({ sort: 'title', difficulty: ['hard'] })).toEqual([6, 3, 12]);
	});
});

describe('facetCounts', () => {
	const count = (
		facet: Parameters<typeof facetCounts>[0],
		options: string[],
		patch: Partial<FilterState>,
		prog: ProgressMap = none
	) => facetCounts(facet, options, problems, state(patch), prog, labels);

	it('counts each option given no filters', () => {
		expect(count('difficulty', ['easy', 'medium', 'hard'], {})).toEqual({
			easy: 2,
			medium: 2,
			hard: 3
		});
		expect(count('cats', ['joins', 'dates', 'having'], {})).toEqual({
			joins: 4,
			dates: 3,
			having: 0
		});
	});

	it('ignores the facet’s own picks for OR facets', () => {
		// Picking Easy must not zero the Medium and Hard counts.
		expect(count('difficulty', ['easy', 'medium', 'hard'], { difficulty: ['easy'] })).toEqual({
			easy: 2,
			medium: 2,
			hard: 3
		});
	});

	it('applies the other filters', () => {
		expect(count('difficulty', ['easy', 'medium', 'hard'], { cats: ['joins'] })).toEqual({
			easy: 1,
			medium: 2,
			hard: 1
		});
		expect(count('cats', ['joins', 'dates'], { difficulty: ['medium', 'hard'] })).toEqual({
			joins: 3,
			dates: 3
		});
	});

	it('narrows category counts in all mode', () => {
		expect(count('cats', ['joins', 'dates', 'lag-lead', 'ctes'], { cats: ['joins'], catMode: 'all' })).toEqual({
			joins: 4,
			dates: 1,
			'lag-lead': 1,
			ctes: 0
		});
	});

	it('counts statuses from progress', () => {
		expect(count('status', ['todo', 'attempted', 'solved'], {}, progress)).toEqual({
			todo: 4,
			attempted: 2,
			solved: 1
		});
	});

	it('respects search', () => {
		expect(count('domains', ['e-commerce', 'hr'], { q: 'department' })).toEqual({
			'e-commerce': 0,
			hr: 1
		});
	});
});

describe('URL query', () => {
	const roundTrip = (s: FilterState) => parseQuery(new URLSearchParams(toQuery(s)), index);

	it('omits defaults', () => {
		expect(toQuery(EMPTY_FILTERS)).toBe('');
		expect(toQuery(state({ catMode: 'all', cats: ['joins'] }))).toBe('cat=joins');
	});

	it('writes readable, comma-separated lists', () => {
		expect(toQuery(state({ difficulty: ['medium', 'hard'], cats: ['joins'] }))).toBe(
			'difficulty=medium,hard&cat=joins'
		);
	});

	it('round-trips every field', () => {
		const s = state({
			difficulty: ['easy', 'hard'],
			cats: ['joins', 'dates'],
			catMode: 'all',
			domains: ['hr'],
			status: ['attempted', 'solved'],
			bookmarked: true,
			noted: true,
			q: 'a & b, #12',
			sort: 'recent'
		});
		expect(roundTrip(s)).toEqual(s);
	});

	it('drops unknown values, dedupes, and puts lists in taxonomy order', () => {
		const s = parseQuery(
			new URLSearchParams('difficulty=HARD,bogus,easy,hard&cat=dates,nope,joins&sort=weird&match=x'),
			index
		);
		expect(s).toEqual(state({ difficulty: ['easy', 'hard'], cats: ['joins', 'dates'] }));
	});

	it('handles an empty or missing query', () => {
		expect(parseQuery(new URLSearchParams(''), index)).toEqual(EMPTY_FILTERS);
		expect(parseQuery(new URLSearchParams('difficulty=&cat=,'), index)).toEqual(EMPTY_FILTERS);
	});

	it('knows when a view is filtered (sort alone is not a filter)', () => {
		expect(isFiltered(state({ sort: 'title' }))).toBe(false);
		expect(isFiltered(state({ q: '  ' }))).toBe(false);
		expect(isFiltered(state({ status: ['todo'] }))).toBe(true);
	});
});

describe('toggle', () => {
	it('adds in canonical order and removes', () => {
		const order = ['easy', 'medium', 'hard'] as const;
		expect(toggle(['hard'], 'easy', order)).toEqual(['easy', 'hard']);
		expect(toggle(['easy', 'hard'], 'easy', order)).toEqual(['hard']);
	});
});

describe('pickRandom', () => {
	it('prefers unsolved problems', () => {
		const seen = new Set<number>();
		for (let i = 0; i < 20; i++) seen.add(pickRandom(problems, progress, () => i / 20)!.id);
		expect(seen.has(2)).toBe(false);
		expect(seen.size).toBe(6);
	});

	it('falls back to solved ones when all are solved', () => {
		const onlySolved = problems.filter((p) => p.id === 2);
		expect(pickRandom(onlySolved, progress, () => 0.99)!.id).toBe(2);
	});

	it('returns undefined for an empty list and never indexes past the end', () => {
		expect(pickRandom([], none)).toBeUndefined();
		expect(pickRandom(problems, none, () => 1)!.id).toBe(12);
	});
});

describe('solvedSummary', () => {
	it('counts solved per difficulty', () => {
		expect(solvedSummary(problems, progress)).toEqual({
			solved: 1,
			total: 7,
			byDifficulty: {
				easy: { solved: 0, total: 2 },
				medium: { solved: 1, total: 2 },
				hard: { solved: 0, total: 3 }
			}
		});
	});
});

describe('Bookmarked (chunk 12i)', () => {
	const marks = new Set(['delivered-revenue', 'top-two-products', 'monthly-retention']);
	const runM = (patch: Partial<FilterState>) => ids(applyFilters(problems, state(patch), progress, labels, marks));

	it('narrows the list, and ANDs with the other statuses instead of adding to them', () => {
		expect(runM({ bookmarked: true })).toEqual([1, 2, 12]);
		expect(runM({ bookmarked: true, status: ['todo'] })).toEqual([12]);
		expect(runM({ bookmarked: true, status: ['todo', 'solved'] })).toEqual([2, 12]);
		expect(runM({ bookmarked: true, difficulty: ['hard'] })).toEqual([12]);
		// Without marks (callers that don't pass them), nothing is bookmarked.
		expect(run({ bookmarked: true })).toEqual([]);
	});

	it('counts: the option counts the view it would leave; status counts respect it', () => {
		expect(bookmarkedCount(problems, EMPTY_FILTERS, progress, labels, marks)).toBe(3);
		expect(bookmarkedCount(problems, state({ status: ['attempted'] }), progress, labels, marks)).toBe(1);
		expect(bookmarkedCount(problems, state({ bookmarked: true, difficulty: ['easy'] }), progress, labels, marks)).toBe(1);
		const c = facetCounts('status', ['todo', 'attempted', 'solved'], problems, state({ bookmarked: true }), progress, labels, marks);
		expect(c).toEqual({ todo: 1, attempted: 1, solved: 1 });
	});

	it('lives in the status parameter, after the statuses, and counts as a filter', () => {
		expect(toQuery(state({ bookmarked: true }))).toBe('status=bookmarked');
		expect(toQuery(state({ bookmarked: true, status: ['todo'] }))).toBe('status=todo,bookmarked');
		expect(parseQuery(new URLSearchParams('status=Bookmarked,solved'), index)).toEqual(
			state({ status: ['solved'], bookmarked: true })
		);
		expect(isFiltered(state({ bookmarked: true }))).toBe(true);
	});
});

describe('Has a note', () => {
	const marks = new Set(['delivered-revenue', 'top-two-products']);
	const notes = new Set(['top-two-products', 'monthly-retention']);
	const runN = (patch: Partial<FilterState>) => ids(applyFilters(problems, state(patch), progress, labels, marks, notes));

	it('narrows the list, and ANDs with the statuses and Bookmarked', () => {
		expect(runN({ noted: true })).toEqual([2, 12]);
		expect(runN({ noted: true, status: ['solved'] })).toEqual([2]);
		expect(runN({ noted: true, bookmarked: true })).toEqual([2]);
		expect(run({ noted: true })).toEqual([]);
	});

	it('counts the view each option would leave', () => {
		expect(notedCount(problems, EMPTY_FILTERS, progress, labels, marks, notes)).toBe(2);
		expect(notedCount(problems, state({ bookmarked: true }), progress, labels, marks, notes)).toBe(1);
		expect(bookmarkedCount(problems, state({ noted: true }), progress, labels, marks, notes)).toBe(1);
		const c = facetCounts('status', ['todo', 'attempted', 'solved'], problems, state({ noted: true }), progress, labels, marks, notes);
		expect(c).toEqual({ todo: 1, attempted: 0, solved: 1 });
	});

	it('lives in the status parameter, last, and counts as a filter', () => {
		expect(toQuery(state({ noted: true }))).toBe('status=noted');
		expect(toQuery(state({ noted: true, bookmarked: true, status: ['todo'] }))).toBe('status=todo,bookmarked,noted');
		expect(parseQuery(new URLSearchParams('status=noted,solved'), index)).toEqual(state({ status: ['solved'], noted: true }));
		expect(isFiltered(state({ noted: true }))).toBe(true);
	});
});

describe('emptyQuery', () => {
	it('writes the filters as the query that found nothing', () => {
		expect(emptyQuery({ ...EMPTY_FILTERS, q: 'zzz' })).toBe(
			"SELECT id, title FROM problems\nWHERE title ILIKE '%zzz%';"
		);
		expect(
			emptyQuery({
				...EMPTY_FILTERS,
				difficulty: ['easy', 'hard'],
				cats: ['joins'],
				domains: ['retail'],
				status: ['solved'],
				bookmarked: true,
				noted: true,
				q: "o'brien"
			})
		).toBe(
			[
				'SELECT id, title FROM problems',
				"WHERE difficulty IN ('easy', 'hard')",
				"  AND 'joins' = ANY(categories)",
				"  AND domain = 'retail'",
				"  AND status = 'solved'",
				'  AND bookmarked',
				'  AND has_note',
				"  AND title ILIKE '%o''brien%';"
			].join('\n')
		);
	});
	it('matches any category with &&, all of them with @>', () => {
		const cats = ['joins', 'ctes'];
		expect(emptyQuery({ ...EMPTY_FILTERS, cats })).toContain("categories && ARRAY['joins', 'ctes']");
		expect(emptyQuery({ ...EMPTY_FILTERS, cats, catMode: 'all' })).toContain("categories @> ARRAY['joins', 'ctes']");
	});
	it('has no WHERE with no filters', () => {
		expect(emptyQuery(EMPTY_FILTERS)).toBe('SELECT id, title FROM problems;');
	});
});

import { describe, expect, it } from 'vitest';
import type { ProblemMeta } from './problems/types';
import type { ProblemProgress, Submission } from './progress/types';
import { highlightSql } from './sql-highlight';
import { byCategory, byDifficulty, featured, nextUp, overall, recentActivity, timeAgo } from './stats';

const meta = (id: number, difficulty: ProblemMeta['difficulty'], categories: string[], added = '2026-12-01'): ProblemMeta => ({
	id,
	slug: `p${id}`,
	title: `Problem ${id}`,
	difficulty,
	categories,
	domain: 'retail',
	ordered: false,
	compareColumnNames: false,
	hints: [],
	added,
	testCount: 5
});
const problems = [
	meta(1, 'easy', ['joins']),
	meta(2, 'medium', ['joins', 'ranking'], '2026-12-03'),
	meta(3, 'hard', ['gaps-islands']),
	meta(4, 'easy', ['filtering'], '2026-12-02')
];
const difficulties = [
	{ slug: 'easy', label: 'Easy' },
	{ slug: 'medium', label: 'Medium' },
	{ slug: 'hard', label: 'Hard' }
];
const categories = [
	{ slug: 'filtering', label: 'Filtering' },
	{ slug: 'joins', label: 'Joins' },
	{ slug: 'having', label: 'HAVING' },
	{ slug: 'ranking', label: 'Ranking' },
	{ slug: 'gaps-islands', label: 'Gaps' }
];
const p = (status: ProblemProgress['status'], lastAttemptAt: string): ProblemProgress => ({
	status,
	lastAttemptAt,
	runs: 1,
	submits: 1
});

describe('progress summaries', () => {
	const prog = {
		p1: p('solved', '2026-12-01T10:00:00Z'),
		p2: p('attempted', '2026-12-02T10:00:00Z'),
		p4: p('attempted', '2026-12-03T10:00:00Z'),
		gone: p('solved', '2026-12-03T10:00:00Z') // a problem no longer in the index
	};

	it('counts only problems in the index', () => {
		expect(overall(problems, prog)).toEqual({ total: 4, solved: 1, attempted: 2 });
	});

	it('tallies by difficulty in taxonomy order and by category, skipping empty categories', () => {
		expect(byDifficulty(problems, difficulties, prog).map((d) => [d.slug, d.total, d.solved, d.attempted])).toEqual([
			['easy', 2, 1, 1],
			['medium', 1, 0, 1],
			['hard', 1, 0, 0]
		]);
		expect(byCategory(problems, categories, prog).map((c) => [c.slug, c.total, c.solved])).toEqual([
			['filtering', 1, 0],
			['joins', 2, 1],
			['ranking', 1, 0],
			['gaps-islands', 1, 0]
		]);
	});

	it('continues the latest unsolved attempt, else starts the easiest unsolved, else is done', () => {
		expect(nextUp(problems, prog)).toMatchObject({ kind: 'continue', problem: { id: 4 } });
		expect(nextUp(problems, { p1: prog.p1 })).toMatchObject({ kind: 'start', problem: { id: 4 } });
		expect(nextUp(problems, {})).toMatchObject({ kind: 'start', problem: { id: 1 } });
		const all = Object.fromEntries(problems.map((x) => [x.slug, p('solved', '2026-12-01T00:00:00Z')]));
		expect(nextUp(problems, all)).toEqual({ kind: 'done' });
	});

	it('features the newest problem of each difficulty', () => {
		expect(featured(problems, difficulties).map((x) => x.id)).toEqual([4, 2, 3]);
	});

	it('merges submissions across problems, newest first', () => {
		const sub = (at: string): Submission => ({ at, verdict: 'wrong', code: '', passed: 0, total: 5 });
		const subs: Record<string, Submission[]> = {
			p1: [sub('2026-12-03T00:00:00Z'), sub('2026-12-01T00:00:00Z')],
			p3: [sub('2026-12-02T00:00:00Z')]
		};
		const got = recentActivity(problems, (s) => subs[s] ?? [], 2);
		expect(got.map((a) => [a.problem.id, a.at.slice(0, 10)])).toEqual([
			[1, '2026-12-03'],
			[3, '2026-12-02']
		]);
	});
});

describe('timeAgo', () => {
	const now = new Date(2026, 11, 5, 18, 0, 0);
	const ago = (ms: number) => new Date(now.getTime() - ms).toISOString();
	it('reads like a person would say it', () => {
		expect(timeAgo(ago(10_000), now)).toBe('just now');
		expect(timeAgo(ago(5 * 60_000), now)).toBe('5 min ago');
		expect(timeAgo(ago(3 * 3_600_000), now)).toBe('3 h ago');
		expect(timeAgo(new Date(2026, 11, 4, 9).toISOString(), now)).toBe('yesterday');
		expect(timeAgo(new Date(2026, 11, 1, 9).toISOString(), now)).toBe('4 days ago');
		expect(timeAgo(new Date(2026, 10, 20, 9).toISOString(), now)).toBe('20 Nov 2026');
		expect(timeAgo('nonsense', now)).toBe('');
	});
});

describe('highlightSql', () => {
	it('marks keywords, strings, numbers, comments and keeps the text intact', () => {
		const code = "SELECT name, count(*) -- n\nFROM t WHERE x = 'a' AND y > 2;";
		const segs = highlightSql(code);
		expect(segs.map((s) => s.text).join('')).toBe(code);
		const cls = (text: string) => segs.find((s) => s.text.includes(text))?.cls;
		expect(cls('SELECT')).toBe('syn-k');
		expect(cls("'a'")).toBe('syn-s');
		expect(cls('2')).toBe('syn-n');
		expect(cls('-- n')).toBe('syn-c');
	});
});

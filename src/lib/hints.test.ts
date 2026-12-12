import { describe, expect, it } from 'vitest';
import { hintParts } from './hints';

/** The parts as one string, code in [brackets]. */
const show = (hint: string, last = true) =>
	hintParts(hint, last)
		.map((p) => (p.code ? `[${p.text}]` : p.text))
		.join('');

describe('hintParts', () => {
	it('turns backticks into code, and keeps everything else as text', () => {
		expect(show('Only `delivered` orders count, not <b>cancelled</b> ones.', false)).toBe(
			'Only [delivered] orders count, not <b>cancelled</b> ones.'
		);
		const parts = hintParts('Use `a` & `b`.', false);
		expect(parts).toEqual([
			{ text: 'Use ', code: false },
			{ text: 'a', code: true },
			{ text: ' & ', code: false },
			{ text: 'b', code: true },
			{ text: '.', code: false }
		]);
	});

	it('leaves a lone backtick, and an earlier hint with no backticks, as plain text', () => {
		expect(show('A ` on its own.', false)).toBe('A ` on its own.');
		expect(show('COUNT(*) counts rows.', false)).toBe('COUNT(*) counts rows.');
	});

	it('highlights the SQL in the last hint only', () => {
		const [, code] = hintParts('Use `COUNT(*)` here.', true);
		expect(code.sql?.map((s) => s.text).join('')).toBe('COUNT(*)');
		expect(code.sql?.some((s) => s.cls === 'syn-f' || s.cls === 'syn-k')).toBe(true);
		expect(hintParts('Use `x` here.', false)[1].sql).toBeUndefined();
	});

	it('finds the SQL in a last hint written without backticks', () => {
		const cases: [string, string][] = [
			[
				"COALESCE(payment_method, 'unknown') labels the missing ones, and COUNT(*) counts every order in the group.",
				"[COALESCE(payment_method, 'unknown')] labels the missing ones, and [COUNT(*)] counts every order in the group."
			],
			['ORDER BY runtime_minutes DESC, title_id LIMIT 5', '[ORDER BY runtime_minutes DESC, title_id LIMIT 5]'],
			[
				'FROM employees e LEFT JOIN employees m ON m.employee_id = e.manager_id',
				'[FROM employees e LEFT JOIN employees m ON m.employee_id = e.manager_id]'
			],
			[
				'On the active dates, day - (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY day))::int gives each streak its own key.',
				'On the active dates, [day - (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY day))::int] gives each streak its own key.'
			],
			[
				'INTERSECT between the two lists keeps the drivers both return, once each. INTERSECT ALL would keep the duplicates.',
				'[INTERSECT] between the two lists keeps the drivers both return, once each. [INTERSECT ALL] would keep the duplicates.'
			],
			[
				"LAG is NULL on a parcel's first row. FILTER doesn't count a NULL comparison.",
				"[LAG] is [NULL] on a parcel's first row. [FILTER] doesn't count a [NULL] comparison."
			],
			[
				'divide by prev.spend itself (or NULLIF(…, 0)), so an empty month gives NULL.',
				'divide by [prev.spend] itself (or [NULLIF(…, 0)]), so an empty month gives [NULL].'
			],
			[
				'An order keeps the one row the LEFT JOIN pads with NULLs, so its count is 1.',
				'An order keeps the one row the [LEFT JOIN] pads with NULLs, so its count is 1.'
			],
			[
				"One pattern: '^\\[(\\w+)\\]$'. Then RANK() OVER w.",
				"One pattern: ['^\\[(\\w+)\\]$']. Then [RANK() OVER w]."
			],
			['keep salary > that average, before 2025-01-01.', 'keep salary > that average, before 2025-01-01.'],
			// A lone keyword that is also an English word stays prose when prose follows it (0055),
			// but stays code at a clause's end.
			[
				'COUNT(p.post_id) after a LEFT JOIN whose ON holds the post conditions gives 0.',
				'[COUNT(p.post_id)] after a [LEFT JOIN] whose ON holds the post conditions gives 0.'
			],
			['then AVG(x) in the same SELECT, and keep it.', 'then [AVG(x)] in the same [SELECT], and keep it.'],
			['the join keeps ON m.id = e.id here', 'the join keeps [ON m.id = e.id] here']
		];
		for (const [hint, want] of cases) expect(show(hint)).toBe(want);
	});

	it('never loses or reorders text', () => {
		const hint = "x <script>alert('hi')</script> SUM(a) & `b` 'c";
		for (const last of [true, false]) expect(hintParts(hint, last).map((p) => p.text).join('')).toBe(hint.replace(/`/g, ''));
	});
});

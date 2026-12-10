// Chunk 12j: the activity calendar and streaks on /progress. A seeded log (with the clock and
// timezone pinned) checks the grid, the streak numbers, the tooltip and the keyboard; a real
// Submit checks that the workspace writes today's cell. Each test gets a fresh browser context.
import { readFileSync } from 'node:fs';
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem, ProblemIndex } from '../src/lib/problems/types';

test.describe.configure({ timeout: 90_000 });

const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const first = [...index.problems].sort((a, b) => a.id - b.id)[0];
const compiled = (slug: string) =>
	JSON.parse(readFileSync(`static/data/problems/${slug}.json`, 'utf8')) as CompiledProblem;

/** Thursday 10 December 2026, midday UTC. */
const NOW = new Date('2026-12-10T12:00:00Z');
const day = (offset: number) => new Date(NOW.getTime() + offset * 86_400_000).toISOString().slice(0, 10);

/** Today 2 (1 solved), the two days before 1 and 3: current streak 3. Nine days in October: longest 9. */
const LOG: Record<string, { runs: number; submits: number; solved: number }> = {
	[day(0)]: { runs: 4, submits: 2, solved: 1 },
	[day(-1)]: { runs: 0, submits: 1, solved: 0 },
	[day(-2)]: { runs: 0, submits: 3, solved: 0 },
	[day(-3)]: { runs: 6, submits: 0, solved: 0 }, // Runs only: no shade, breaks the streak
	...Object.fromEntries(
		Array.from({ length: 9 }, (_, i) => [day(-60 + i), { runs: 0, submits: i + 1, solved: i % 3 === 0 ? 1 : 0 }])
	)
};

async function seeded(page: Page, log: object | null, theme: 'light' | 'dark' = 'light') {
	await page.clock.setFixedTime(NOW);
	await page.addInitScript(
		({ log, theme }) => {
			if (log) localStorage.setItem('sql-atlas:v1:activity', JSON.stringify(log));
			localStorage.setItem('sql-atlas:v1:prefs', JSON.stringify({ theme }));
		},
		{ log, theme }
	);
	await page.goto('progress/');
	await expect(page.locator('[data-calendar]')).toBeVisible();
}

const cell = (page: Page, key: string) => page.locator(`[data-calendar] [data-day="${key}"]`);

test.describe('seeded log', () => {
	test.use({ timezoneId: 'UTC', reducedMotion: 'reduce' });

	test('an empty browser: a blank year and zero streaks', async ({ page }) => {
		await seeded(page, null);
		// 52 full weeks plus Monday to Thursday of this one; Friday to Sunday are blank.
		await expect(page.locator('[data-calendar] [data-day]')).toHaveCount(52 * 7 + 4);
		await expect(page.locator('[data-calendar] [data-level="0"]')).toHaveCount(52 * 7 + 4);
		await expect(page.locator('[data-streak="current"] b')).toHaveText('0');
		await expect(page.locator('[data-streak="longest"] b')).toHaveText('0');
		await expect(page.locator('[data-active-days]')).toHaveText('No submissions in the last year yet');
		await expect(page.getByRole('application', { name: 'No submissions in the last year yet.' })).toBeVisible();
	});

	test('cells, streaks, month labels and the summary', async ({ page }) => {
		await seeded(page, LOG);
		await expect(page.locator('[data-calendar] [data-day]').first()).toHaveAttribute('data-day', '2025-12-08');
		await expect(cell(page, day(0))).toHaveAttribute('data-level', '2');
		await expect(cell(page, day(-2))).toHaveAttribute('data-level', '2');
		await expect(cell(page, day(-3))).toHaveAttribute('data-level', '0');
		await expect(cell(page, day(-52))).toHaveAttribute('data-level', '4'); // 9 submissions
		await expect(page.locator('[data-streak="current"] b')).toHaveText('3');
		await expect(page.locator('[data-streak="longest"] b')).toHaveText('9');
		await expect(page.locator('[data-active-days]')).toHaveText('Active on 12 days in the last year');
		await expect(
			page.getByRole('application', {
				name: 'Active on 12 days in the last year; current streak 3 days, longest 9.'
			})
		).toBeVisible();
		await expect(page.locator('[data-calendar] .months')).toContainText('Jan');
	});

	test('hover shows a day; the keyboard walks the days and announces each', async ({ page }) => {
		await seeded(page, LOG);
		await cell(page, day(0)).hover();
		await expect(page.locator('[data-tip]')).toHaveText('2 submissions, 1 solved, 4 runs · Thu 10 Dec');
		await cell(page, day(-3)).hover();
		await expect(page.locator('[data-tip]')).toHaveText('No submissions, 6 runs · Mon 7 Dec');
		await page.mouse.move(0, 0);
		await expect(page.locator('[data-tip]')).toHaveCount(0);

		const grid = page.getByRole('application');
		await grid.focus();
		const live = page.locator('[data-cal-live]');
		await expect(live).toHaveText('2 submissions, 1 solved, 4 runs · Thu 10 Dec');
		await expect(page.locator('[data-tip]')).toBeVisible();
		await page.keyboard.press('ArrowUp');
		await expect(live).toHaveText('1 submission · Wed 9 Dec');
		await page.keyboard.press('ArrowLeft');
		await expect(live).toHaveText('No submissions · Wed 2 Dec');
		await page.keyboard.press('End');
		await page.keyboard.press('ArrowDown'); // tomorrow isn't in the grid: stays on today
		await expect(live).toHaveText(/Thu 10 Dec$/);
		await page.keyboard.press('Home');
		await expect(live).toHaveText('No submissions · Mon 8 Dec 2025');
		await page.keyboard.press('Tab');
		await expect(live).toHaveText('');
	});

	for (const theme of ['light', 'dark'] as const) {
		test(`axe, ${theme} theme, with a seeded year`, async ({ page, browserName }) => {
			test.skip(browserName !== 'chromium', 'axe runs in Chrome only (as in a11y.spec.ts)');
			await seeded(page, LOG, theme);
			await expect(page.locator('html')).toHaveAttribute('data-theme', theme);
			await page.getByRole('application').focus();
			const { violations } = await new AxeBuilder({ page })
				.withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'])
				.analyze();
			expect(violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`)).toEqual([]);
		});
	}
});

test('a Submit in the workspace lands on today’s cell and starts a streak', async ({ page }) => {
	await page.goto(`problems/${first.slug}/`);
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(compiled(first.slug).solution);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator('[data-verdict="accepted"]')).toBeVisible({ timeout: 20_000 });

	await page.goto('progress/');
	const today = await page.evaluate(() => {
		const d = new Date();
		return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
	});
	await expect(cell(page, today)).toHaveAttribute('data-level', '1');
	await expect(page.locator('[data-streak="current"] b')).toHaveText('1');
	await cell(page, today).hover();
	await expect(page.locator('[data-tip]')).toHaveText(/^1 submission, 1 solved · /);
});

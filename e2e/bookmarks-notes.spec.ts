// Chunk 12i: bookmarks and notes. A star beside the problem title (and Shift+Alt+S), a Notes tab
// saved as you type, both shown in the problem list, Bookmarked and Has a note options in the Status
// filter, and a Bookmarked count on /progress. Axe in both themes.
import { readFileSync } from 'node:fs';
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';
import type { ProblemIndex } from '../src/lib/problems/types';

test.describe.configure({ timeout: 90_000 });
test.use({ reducedMotion: 'reduce' });

const PREFS = 'sql-atlas:v1:prefs';
const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const [first, second, third] = [...index.problems].sort((a, b) => a.id - b.id);

async function open(page: Page, slug: string) {
	await page.goto(`problems/${slug}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
}
const star = (page: Page) => page.locator('[data-bookmark]');
const row = (page: Page, title: string) => page.locator('.body [role="row"]').filter({ hasText: title });
const rows = (page: Page) => page.locator('.body [role="row"]');

test('the star bookmarks a problem, survives a reload, and the shortcut works from the editor', async ({ page }) => {
	await open(page, first.slug);
	await expect(star(page)).toHaveAttribute('aria-pressed', 'false');
	await star(page).click();
	await expect(star(page)).toHaveAttribute('aria-pressed', 'true');

	await page.reload();
	await expect(star(page)).toHaveAttribute('aria-pressed', 'true');

	// From the editor: the key toggles and screen readers hear it; the editor's text is untouched.
	await page.locator('.cm-content').focus();
	const before = await page.locator('.cm-content').textContent();
	await page.keyboard.press('Shift+Alt+KeyS');
	await expect(star(page)).toHaveAttribute('aria-pressed', 'false');
	await expect(page.locator('[data-announce]')).toContainText('Bookmark removed');
	expect(await page.locator('.cm-content').textContent()).toBe(before);
	await page.keyboard.press('Shift+Alt+KeyS');
	await expect(star(page)).toHaveAttribute('aria-pressed', 'true');

	// The shortcut sheet lists it.
	await page.locator('[data-shortcuts-open]').click();
	await expect(page.getByText('Bookmark this problem, or remove the bookmark')).toBeVisible();
});

test('the list marks bookmarks, filters on them (narrowing a status), and /progress links there', async ({ page }) => {
	await open(page, first.slug);
	await star(page).click();
	await open(page, second.slug);
	await star(page).click();
	await expect(star(page)).toHaveAttribute('aria-pressed', 'true');

	await page.goto('problems/');
	await expect(row(page, first.title).locator('[data-bookmarked]')).toBeVisible();
	await expect(row(page, second.title).locator('[data-bookmarked]')).toBeVisible();
	await expect(row(page, third.title).locator('[data-bookmarked]')).toHaveCount(0);

	// Status → Bookmarked, from the menu.
	await page.getByRole('button', { name: 'Status' }).click();
	const option = page.getByRole('checkbox', { name: /Bookmarked/ });
	await expect(option.locator('xpath=..')).toContainText('2');
	await option.check();
	await expect(page).toHaveURL(/status=bookmarked/);
	await expect(rows(page)).toHaveCount(2);
	await expect(page.getByRole('button', { name: 'Remove filter Bookmarked' })).toBeVisible();

	// Narrows, not widens: Not started + Bookmarked is still the two bookmarks (neither started).
	await page.getByRole('checkbox', { name: /Not started/ }).check();
	await expect(page).toHaveURL(/status=todo,bookmarked/);
	await expect(rows(page)).toHaveCount(2);
	await page.getByRole('checkbox', { name: /Solved/ }).check();
	await page.getByRole('checkbox', { name: /Not started/ }).uncheck();
	await expect(rows(page)).toHaveCount(0);

	// A link straight to it.
	await page.goto('problems/?status=bookmarked');
	await expect(rows(page)).toHaveCount(2);

	await page.goto('progress/');
	const count = page.locator('[data-bookmarked-count]');
	await expect(count).toHaveText(/2\s*bookmarked/);
	await count.click();
	await expect(page).toHaveURL(/problems\/\?status=bookmarked/);
	await expect(rows(page)).toHaveCount(2);
});

test('a note saves as you type, survives a reload, stays with its problem, and shows in the list', async ({ page }) => {
	const text = 'The trick: LEFT JOIN, then COUNT(o.id), not COUNT(*).';
	await open(page, first.slug);
	await page.getByRole('tab', { name: 'Notes' }).click();
	const box = page.locator('[data-note]');
	await expect(box).toHaveAttribute('maxlength', '5000');
	await box.fill(text);
	await expect(page.locator('[data-note-saved]')).toHaveText('Saved');
	await expect(page.locator('[data-note-dot]')).toBeVisible();

	await page.reload();
	await page.getByRole('tab', { name: 'Notes' }).click();
	await expect(page.locator('[data-note]')).toHaveValue(text);

	// Next keeps the page but not the note; Prev brings it back. Typing then leaving at once
	// still saves (the pending text is flushed on the way out).
	await page.getByRole('link', { name: 'Next' }).click();
	await expect(page).toHaveURL(new RegExp(`/problems/${second.slug}/`));
	await page.getByRole('tab', { name: 'Notes' }).click();
	await expect(page.locator('[data-note]')).toHaveValue('');
	await page.locator('[data-note]').fill('second problem');
	await page.getByRole('link', { name: 'Prev' }).click();
	await expect(page).toHaveURL(new RegExp(`/problems/${first.slug}/`));
	await page.getByRole('tab', { name: 'Notes' }).click();
	await expect(page.locator('[data-note]')).toHaveValue(text);

	await page.goto('problems/');
	await expect(row(page, first.title).locator('[data-noted]')).toBeVisible();
	await expect(row(page, second.title).locator('[data-noted]')).toBeVisible();
	await expect(row(page, third.title).locator('[data-noted]')).toHaveCount(0);

	// Status → Has a note, from the menu; its chip removes it.
	await page.getByRole('button', { name: 'Status' }).click();
	const option = page.getByRole('checkbox', { name: /Has a note/ });
	await expect(option.locator('xpath=..')).toContainText('2');
	await option.check();
	await expect(page).toHaveURL(/status=noted/);
	await expect(rows(page)).toHaveCount(2);
	await page.getByRole('button', { name: 'Remove filter Has a note' }).click();
	await expect(rows(page)).toHaveCount(index.problems.length);

	// Clearing a note takes its mark away.
	await open(page, first.slug);
	await page.getByRole('tab', { name: 'Notes' }).click();
	await page.locator('[data-note]').fill('');
	await expect(page.locator('[data-note-saved]')).toBeVisible();
	await expect(page.locator('[data-note-dot]')).toHaveCount(0);
	await page.goto('problems/');
	await expect(row(page, first.title).locator('[data-noted]')).toHaveCount(0);
});

test('the counter shows near the cap, and the textarea stops at 5,000 characters', async ({ page }) => {
	await open(page, first.slug);
	await page.getByRole('tab', { name: 'Notes' }).click();
	const box = page.locator('[data-note]');
	await box.fill('x'.repeat(4000));
	await expect(page.locator('[data-note-count]')).toHaveCount(0);
	await box.fill('x'.repeat(4600));
	await expect(page.locator('[data-note-count]')).toHaveText('4,600 / 5,000');
	await box.fill('x'.repeat(4999));
	await box.press('End');
	await page.keyboard.type('yz');
	await expect(box).toHaveValue('x'.repeat(4999) + 'y');
	await expect(page.locator('[data-note-count]')).toHaveText('5,000 / 5,000');
	await expect(page.locator('[data-note-saved]')).toBeVisible();
});

for (const theme of ['light', 'dark'] as const) {
	test(`axe: star, Notes tab and the list with marks and the Status menu, ${theme}`, async ({ page }) => {
		await page.addInitScript(([k, t]) => localStorage.setItem(k, JSON.stringify({ theme: t })), [PREFS, theme] as const);
		const scan = async (what: string) => {
			const { violations } = await new AxeBuilder({ page })
				.withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'])
				.analyze();
			const found = violations.flatMap((v) => v.nodes.map((n) => `${what} · ${v.id}: ${n.target.join(' ')} ${n.failureSummary}`));
			expect(found).toEqual([]);
		};
		await open(page, first.slug);
		await star(page).click();
		await page.getByRole('tab', { name: 'Notes' }).click();
		await page.locator('[data-note]').fill('x'.repeat(4700));
		await expect(page.locator('[data-note-saved]')).toBeVisible();
		await scan('workspace');

		await page.goto('problems/?status=bookmarked');
		await expect(rows(page)).toHaveCount(1);
		await page.getByRole('button', { name: 'Status' }).click();
		await scan('list');

		await page.goto('progress/');
		await expect(page.locator('[data-bookmarked-count]')).toBeVisible();
		await scan('progress');
	});
}

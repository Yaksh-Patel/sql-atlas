// Chunk 9: every v1 page is reachable from the nav; the Hints, Solution and Submissions tabs;
// the home page's progress views; and /progress (rings, topics, activity, reset).
// Each test gets a fresh browser context (empty storage).
import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem, ProblemIndex } from '../src/lib/problems/types';
import { featured } from '../src/lib/stats';

test.describe.configure({ timeout: 90_000 });

const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const byId = [...index.problems].sort((a, b) => a.id - b.id);
const withHints = byId.find((p) => p.hints.length >= 2)!;
const withAlts = byId.find((p) => compiled(p.slug).alternatives.length > 0)!;
function compiled(slug: string) {
	return JSON.parse(readFileSync(`static/data/problems/${slug}.json`, 'utf8')) as CompiledProblem;
}

async function open(page: Page, slug: string) {
	await page.goto(`problems/${slug}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
}
async function type(page: Page, sql: string) {
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+a');
	// Firefox's driver rejects insertText(''), so an empty editor is a Backspace over the selection.
	if (sql) await page.keyboard.insertText(sql);
	else await page.keyboard.press('Backspace');
}
async function submit(page: Page, sql: string, verdict: string) {
	await type(page, sql);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator(`[data-verdict="${verdict}"]`)).toBeVisible({ timeout: 20_000 });
}
const editorText = (page: Page) =>
	page.locator('.cm-content').evaluate((el) => (el as HTMLElement).innerText.replace(/ /g, ' '));
const squash = (s: string) => s.replace(/\s+/g, ' ').trim();

test('every v1 page is reachable from the nav and renders', async ({ page }) => {
	const errors: string[] = [];
	page.on('pageerror', (e) => errors.push(e.message));
	const nav = page.getByRole('navigation', { name: 'Primary' });

	await page.goto('');
	await expect(page.locator('h1')).toContainText('Write SQL');
	await expect(page.locator('.feat li')).toHaveCount(index.difficulties.filter((d) => byId.some((p) => p.difficulty === d.slug)).length);

	await nav.getByRole('link', { name: 'Problems' }).click();
	await expect(page).toHaveURL(/\/problems\/$/);
	await expect(page.locator('.body [role="row"]')).toHaveCount(byId.length);

	await page.locator('.body [role="row"] a').first().click();
	await expect(page.locator('.ws h1')).toContainText(byId[0].title);

	await nav.getByRole('link', { name: 'Study plans' }).click();
	await expect(page).toHaveURL(/\/plans\/$/);
	await expect(page.getByRole('heading', { level: 1, name: 'Study plans' })).toBeVisible();

	await nav.getByRole('link', { name: 'Progress' }).click();
	await expect(page).toHaveURL(/\/progress\/$/);
	await expect(page.getByRole('heading', { level: 1, name: 'Your progress' })).toBeVisible();
	await expect(page.locator('[data-totals]')).toContainText('0 solved');

	await nav.getByRole('link', { name: 'About' }).click();
	await expect(page).toHaveURL(/\/about\/$/);
	await expect(page.getByRole('heading', { level: 1 })).toBeVisible();

	await page.getByRole('link', { name: 'SQL Atlas home' }).click();
	await expect(page.getByRole('heading', { level: 1, name: /Write SQL/ })).toBeVisible();

	const res = await page.goto('no-such-page/');
	expect(res?.status()).toBe(404);
	await expect(page.locator('h1')).toBeVisible();
	expect(errors).toEqual([]);
});

test('Run and Submit show their shortcuts inside the buttons', async ({ page }) => {
	await open(page, byId[0].slug);
	// ⌘ symbols on macOS, Ctrl words elsewhere (CI runs on Linux).
	const mac = await page.evaluate(() => /Mac/.test(navigator.platform));
	await expect(page.locator('.actions .run kbd')).toHaveText(mac ? '⌘↵' : 'Ctrl+↵');
	await expect(page.locator('.actions .submit kbd')).toHaveText(mac ? '⌘⇧↵' : 'Ctrl+Shift+↵');
	await expect(page.locator('.kbd-hint')).toHaveCount(0);
});

test('hints open one at a time and reset on another problem', async ({ page }) => {
	await open(page, withHints.slug);
	await page.getByRole('tab', { name: 'Hints' }).click();
	const shown = page.locator('.hint.shown');
	await expect(shown).toHaveCount(0);
	await page.getByRole('button', { name: 'Show hint 1' }).click();
	await expect(shown).toHaveCount(1);
	await expect(shown.first()).toContainText(withHints.hints[0]);
	await expect(page.getByRole('button', { name: 'Show hint 3' })).toHaveCount(0);
	await page.getByRole('button', { name: 'Show hint 2' }).click();
	await expect(shown).toHaveCount(2);

	const other = byId.find((p) => p.slug !== withHints.slug)!;
	await page.goto(`problems/${other.slug}/`);
	await page.goto(`problems/${withHints.slug}/`);
	await page.getByRole('tab', { name: 'Hints' }).click();
	await expect(shown).toHaveCount(0);
});

test('the solution is gated until solved, then opens directly', async ({ page }) => {
	const p = compiled(withAlts.slug);
	await open(page, withAlts.slug);
	await page.getByRole('tab', { name: 'Solution' }).click();
	await expect(page.locator('[data-gate]')).toBeVisible();
	await expect(page.locator('.sqlblock')).toHaveCount(0);

	await page.getByRole('button', { name: 'Show solution' }).click();
	await expect(page.locator('.sqlblock').first()).toContainText('SELECT');
	await expect(page.locator('.alt')).toHaveCount(p.alternatives.length);
	// The explanation's SQL is coloured like the editor.
	await expect(page.locator('.explain .syn-k').first()).toBeVisible();

	// Copy to editor, then submit it: accepted.
	await page.getByRole('button', { name: 'Copy to editor' }).click();
	await expect(page.locator('.loaded')).toContainText('reference solution');
	await expect.poll(async () => squash(await editorText(page))).toBe(squash(p.solution));
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator('[data-verdict="accepted"]')).toBeVisible({ timeout: 20_000 });

	// Solved: a later visit opens the solution with no gate.
	await page.reload();
	await page.getByRole('tab', { name: 'Solution' }).click();
	await expect(page.locator('[data-gate]')).toHaveCount(0);
	await expect(page.locator('.sqlblock').first()).toBeVisible();
});

test('submissions are listed newest first and load back into the editor', async ({ page }) => {
	const p = compiled(byId[0].slug);
	await open(page, byId[0].slug);
	await page.getByRole('tab', { name: 'Submissions' }).click();
	await expect(page.locator('[data-sub]')).toHaveCount(0);

	await submit(page, 'SELECT 1 AS wrong_one', 'wrong');
	await submit(page, p.solution, 'accepted');
	await expect(page.locator('#tab-submissions .count')).toHaveText('2');
	const subs = page.locator('[data-sub]');
	await expect(subs).toHaveCount(2);
	await expect(subs.nth(0)).toHaveAttribute('data-sub', 'accepted');
	await expect(subs.nth(1)).toHaveAttribute('data-sub', 'wrong');
	await expect(subs.nth(1)).toContainText(`0/${p.tests.length} tests`);

	await subs.nth(1).locator('summary').click();
	await subs.nth(1).getByRole('button', { name: 'Load into editor' }).click();
	await expect.poll(() => editorText(page)).toContain('SELECT 1 AS wrong_one');
	// One undo brings back what was there.
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+z');
	await expect.poll(async () => squash(await editorText(page))).toBe(squash(p.solution));
});

test('home: start, continue, featured and topics follow progress', async ({ page }) => {
	await page.goto('');
	await expect(page.locator('[data-next="start"]')).toBeVisible();
	await expect(page.locator('[data-home-solved] .big')).toHaveText('0');

	// The newest Easy problem is the one featured on the home page.
	const target = featured(index.problems, index.difficulties)[0];
	await open(page, target.slug);
	await submit(page, 'SELECT 1', 'wrong');

	await page.goto('');
	const next = page.locator('[data-next="continue"]');
	await expect(next).toContainText(target.title);
	await expect(page.locator('.feat-card').filter({ hasText: target.title }).locator('.st')).toContainText(
		'Attempted'
	);

	// A topic card opens the filtered list.
	const cat = target.categories[0];
	await page.locator('.cat').filter({ hasText: index.categories.find((c) => c.slug === cat)!.label }).first().click();
	await expect(page).toHaveURL(new RegExp(`/problems/\\?cat=${cat}$`));
	await expect(page.locator('.body [role="row"]').first()).toBeVisible();

	await page.goto('');
	await page.locator('[data-next="continue"]').click();
	await expect(page.locator('.ws h1')).toContainText(target.title);
});

test('progress page: rings, topics, recent submissions, and a typed reset', async ({ page }) => {
	await open(page, byId[0].slug);
	await submit(page, compiled(byId[0].slug).solution, 'accepted');
	await page.goto('progress/');

	await expect(page.locator('[data-totals]')).toContainText('1 solved');
	await expect(page.getByRole('img', { name: `All problems: 1 of ${byId.length} solved` })).toBeVisible();
	await expect(page.locator('[data-activity] li')).toHaveCount(1);
	await expect(page.locator('[data-activity] li')).toContainText(byId[0].title);
	await expect(page.locator('[data-cats] li').first()).toBeVisible();

	const button = page.getByRole('button', { name: 'Reset all progress' });
	await expect(button).toBeDisabled();
	await page.locator('[data-reset-input]').fill('rest');
	await expect(button).toBeDisabled();
	await page.locator('[data-reset-input]').fill('reset');
	await button.click();

	await expect(page.locator('[data-totals]')).toContainText('0 solved');
	await expect(page.locator('[data-activity]')).toHaveCount(0);
	const keys = await page.evaluate(() => Object.keys(localStorage));
	expect(keys.filter((k) => k.startsWith('sql-atlas:v1:progress:backup:'))).toHaveLength(1);
	expect(keys.some((k) => k.startsWith('sql-atlas:v1:subs:'))).toBe(false);

	await page.goto('problems/');
	await expect(page.locator('.summary .big')).toHaveText('0');
});

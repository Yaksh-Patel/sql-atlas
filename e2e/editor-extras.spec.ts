// Chunk 12f: editor extras. The settings menu (gear), coloured brackets, indentation guides and
// Vim key bindings: each switch works, is saved across reloads, keeps the keyboard ways out of
// the editor, and passes axe in both themes.
import { readFileSync } from 'node:fs';
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem } from '../src/lib/problems/types';

const SLUG = 'delivered-revenue-by-payment-method';
const problem = JSON.parse(readFileSync(`static/data/problems/${SLUG}.json`, 'utf8')) as CompiledProblem;
const PREFS = 'sql-atlas:v1:prefs';

test.describe.configure({ timeout: 90_000 });
test.use({ reducedMotion: 'reduce' });

const NESTED = `SELECT f(g(h(1)))
FROM (
    SELECT 1
) t`;

async function open(page: Page) {
	await page.goto(`problems/${SLUG}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
}
async function type(page: Page, sql: string) {
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(sql);
}
const text = (page: Page) =>
	page.locator('.cm-content').evaluate((el) =>
		[...el.querySelectorAll('.cm-line')].map((l) => (l.textContent ?? '').replace(/ /g, ' ')).join('\n')
	);
const prefs = (page: Page) =>
	page.evaluate((k) => JSON.parse(localStorage.getItem(k) ?? '{}') as Record<string, unknown>, PREFS);
const gear = (page: Page) => page.getByRole('button', { name: 'Editor settings' });
const setting = (page: Page, key: string) => page.locator(`[data-setting=${key}]`);

async function toggle(page: Page, key: string) {
	if ((await gear(page).getAttribute('aria-expanded')) !== 'true') await gear(page).click();
	await setting(page, key).click();
}

test('settings menu: opens, Escape closes and hands focus back, Tab out closes', async ({ page }) => {
	await open(page);
	await gear(page).click();
	const panel = page.getByRole('group', { name: 'Editor settings' });
	await expect(panel).toBeVisible();
	await expect(page.getByRole('switch', { name: 'Coloured brackets' })).toBeChecked();
	await expect(page.getByRole('switch', { name: 'Indentation guides' })).toBeChecked();
	await expect(page.getByRole('switch', { name: 'Vim key bindings' })).not.toBeChecked();
	await expect(page.getByRole('switch', { name: 'Check as you type' })).toBeChecked();
	await setting(page, 'brackets').focus();
	await page.keyboard.press('Escape');
	await expect(panel).toBeHidden();
	await expect(gear(page)).toBeFocused();
	await expect(gear(page)).toHaveAttribute('aria-expanded', 'false');
	// Escape in the menu must not reach the editor or anything behind it.
	await expect(page.locator('.cm-content')).not.toBeFocused();

	await gear(page).click();
	await setting(page, 'vim').focus();
	await page.keyboard.press('Tab');
	await expect(panel).toBeHidden();

	await gear(page).click();
	// A press outside closes it (the left edge: the open panel covers the editor's middle).
	await page.locator('.cm-content').click({ position: { x: 40, y: 20 } });
	await expect(panel).toBeHidden();
});

test('coloured brackets: by depth, never in strings, off and on, remembered', async ({ page }) => {
	await open(page);
	await type(page, `${NESTED} WHERE x = ')('`);
	const depthOf = (n: number) => page.locator(`.cm-content .cm-bracket-${n}`);
	// f( g( h( ... ))) and the subquery's ( ): depth 0, 1, 2 and 0 again.
	await expect(depthOf(1)).toHaveCount(4);
	await expect(depthOf(2)).toHaveCount(2);
	await expect(depthOf(3)).toHaveCount(2);
	// The highlighter's own span inside the mark must take the depth colour too.
	const colours = await page.locator('.cm-content .cm-bracket').evaluateAll((els) =>
		els.map((e) => getComputedStyle((e.firstElementChild as HTMLElement | null) ?? e).color)
	);
	expect(new Set(colours).size).toBe(3);

	await toggle(page, 'brackets');
	await expect(page.locator('.cm-content .cm-bracket')).toHaveCount(0);
	expect((await prefs(page)).editorBrackets).toBe(false);
	await page.reload();
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect(page.locator('.cm-content .cm-bracket')).toHaveCount(0);
	await toggle(page, 'brackets');
	await expect(page.locator('.cm-content .cm-bracket').first()).toBeVisible();
	expect((await prefs(page)).editorBrackets).toBe(true);
});

test('indentation guides: drawn at 4-space steps, off and on, remembered', async ({ page }) => {
	await open(page);
	await type(page, 'SELECT 1');
	// Tab indents by four spaces, as the formatter does.
	await page.keyboard.press('Home');
	await page.keyboard.press('Tab');
	expect(await text(page)).toBe('    SELECT 1');

	await type(page, NESTED);
	const guided = page.locator('.cm-content .cm-indent-markers');
	await expect(guided).toHaveCount(1); // the subquery's indented line
	await toggle(page, 'guides');
	await expect(guided).toHaveCount(0);
	expect((await prefs(page)).editorGuides).toBe(false);
	await page.reload();
	await expect(page.locator('.cm-content')).toBeVisible();
	await type(page, NESTED);
	await expect(guided).toHaveCount(0);
	await toggle(page, 'guides');
	await expect(guided).toHaveCount(1);
});

test('vim: modes, editing, Run still works, Escape then Tab leaves, remembered', async ({ page }) => {
	await open(page);
	await type(page, 'SELECT 1\nSELECT 2\nSELECT 3');
	await toggle(page, 'vim');
	await page.keyboard.press('Escape'); // closes the menu, focus back on the gear
	expect((await prefs(page)).editorVim).toBe(true);
	await expect(page.locator('[data-vim=on]').first()).toBeAttached();

	await page.locator('.cm-content').focus();
	const mode = page.locator('.cm-vim-panel').first();
	await page.keyboard.press('ControlOrMeta+Home');
	await expect(mode).toContainText('NORMAL');
	await page.keyboard.type('jdd'); // delete the second line
	expect(await text(page)).toBe('SELECT 1\nSELECT 3');
	await page.keyboard.type('u');
	expect(await text(page)).toBe('SELECT 1\nSELECT 2\nSELECT 3');
	// In visual mode "(" is a motion, not "wrap the selection in brackets".
	await page.keyboard.type('gg0ve(');
	expect(await text(page)).toBe('SELECT 1\nSELECT 2\nSELECT 3');
	await page.keyboard.press('Escape');
	await page.keyboard.type('Ax');
	await expect(mode).toContainText('INSERT');
	expect(await text(page)).toBe('SELECT 1x\nSELECT 2\nSELECT 3');
	await page.keyboard.press('Backspace');

	// Escape (back to normal mode) then Tab leaves the editor; Shift+Tab comes back.
	await page.keyboard.press('Escape');
	await expect(mode).toContainText('NORMAL');
	await page.keyboard.press('Tab');
	await expect(page.locator('.cm-content').first()).not.toBeFocused();
	await page.keyboard.press('Shift+Tab');
	await expect(page.locator('.cm-content').first()).toBeFocused();

	// Run and Submit keys win over Vim.
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
	// Clear with Vim's own keys (Ctrl+A in insert mode is a Vim command on Linux and Windows).
	await page.keyboard.type('ggdGi');
	await page.keyboard.insertText(problem.solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(page.locator('[data-announce]')).toContainText('matches the expected output', { timeout: 20_000 });

	await page.reload();
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect(page.locator('[data-vim=on]').first()).toBeAttached();
	await toggle(page, 'vim');
	await expect(page.locator('[data-vim=on]')).toHaveCount(0);
	await expect(page.locator('.cm-vim-panel')).toHaveCount(0);
	expect((await prefs(page)).editorVim).toBe(false);
});

test('check as you type: an error typed while the engine starts is underlined once it is ready', async ({ page }) => {
	await open(page);
	await type(page, `SELECT nope FROM ${problem.tables[0].name}`);
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
	await expect(page.locator('.cm-content .cm-lintRange-error')).toHaveText('nope');
});

test('check as you type: underlines what Postgres rejects, clears when fixed, can be turned off', async ({ page }) => {
	const table = problem.tables[0].name;
	await open(page);
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
	const underline = page.locator('.cm-content .cm-lintRange-error');

	// A typo in the first keyword, and a statement that parses but isn't a query.
	await type(page, 'SELEC 1');
	await expect(underline).toHaveText('SELEC');
	await type(page, `-- remove\nDELETE FROM ${table}`);
	await expect(underline).toHaveText('DELETE');
	await underline.hover();
	await expect(page.locator('.cm-tooltip-lint')).toContainText('Only SELECT queries are graded');

	await type(page, `SELECT nope FROM ${table}`);
	await expect(underline).toHaveText('nope');
	await underline.hover();
	await expect(page.locator('.cm-tooltip-lint')).toContainText('column "nope" does not exist');

	await type(page, `SELECT * FROM ${table} WHERE (`);
	await expect(underline).toHaveText('(');

	await type(page, `SELECT * FROM ${table}`);
	await expect(underline).toHaveCount(0);

	// Only names and syntax are checked; nothing runs, so a sleep shows nothing and Run is still
	// quick to start afterwards.
	await type(page, 'SELECT pg_sleep(3)');
	await page.waitForTimeout(1500);
	await expect(underline).toHaveCount(0);

	await toggle(page, 'check');
	expect((await prefs(page)).editorCheck).toBe(false);
	await type(page, 'SELEC 1');
	await page.waitForTimeout(1500);
	await expect(underline).toHaveCount(0);
	await page.reload();
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
	await type(page, 'SELEC 1');
	await page.waitForTimeout(1500);
	await expect(underline).toHaveCount(0);
	await toggle(page, 'check');
	await page.keyboard.press('Escape');
	await page.locator('.cm-content').focus();
	await page.keyboard.press('End');
	await page.keyboard.insertText(' ');
	await expect(underline).toHaveText('SELEC');
});

for (const theme of ['light', 'dark'] as const) {
	test(`axe: settings menu open and Vim's mode line, ${theme}`, async ({ page }) => {
		await page.addInitScript(
			([k, t]) => localStorage.setItem(k, JSON.stringify({ theme: t, editorVim: true })),
			[PREFS, theme] as const
		);
		await open(page);
		await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
		await type(page, `SELECT nope FROM ${problem.tables[0].name}`);
		await expect(page.locator('.cm-lintRange-error')).toHaveText('nope');
		await expect(page.locator('[data-vim=on]').first()).toBeAttached();
		await page.keyboard.press('Escape');
		await expect(page.locator('.cm-vim-panel').first()).toContainText('NORMAL');
		await gear(page).click();
		await expect(page.getByRole('group', { name: 'Editor settings' })).toBeVisible();
		const { violations } = await new AxeBuilder({ page })
			.withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'])
			.analyze();
		const found = violations.flatMap((v) => v.nodes.map((n) => `${v.id}: ${n.target.join(' ')} ${n.failureSummary}`));
		expect(found).toEqual([]);
	});
}

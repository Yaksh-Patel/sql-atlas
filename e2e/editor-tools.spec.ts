// Chunk 9b: VS Code-style editing. Find/replace, ⌘D and multiple cursors, format (one undo),
// Run selection vs Submit, hover help, function snippets, click to insert, wrap, shortcuts sheet.
import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem } from '../src/lib/problems/types';

const SLUG = 'delivered-revenue-by-payment-method';
const problem = JSON.parse(readFileSync(`static/data/problems/${SLUG}.json`, 'utf8')) as CompiledProblem;
const table = problem.tables[0];

test.describe.configure({ timeout: 90_000 });

async function open(page: Page) {
	await page.goto(`problems/${SLUG}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
}
async function waitReady(page: Page) {
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
}
async function type(page: Page, sql: string) {
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+a');
	// Firefox's driver rejects insertText(''), so an empty editor is a Backspace over the selection.
	if (sql) await page.keyboard.insertText(sql);
	else await page.keyboard.press('Backspace');
}
const text = (page: Page) =>
	page.locator('.cm-content').evaluate((el) =>
		// textContent: an empty line's <br> would read as an extra newline in innerText.
		[...el.querySelectorAll('.cm-line')].map((l) => (l.textContent ?? '').replace(/\u00a0/g, ' ')).join('\n')
	);
/** Puts the cursor at the start of the first occurrence of `word` (selecting it with `select`). */
async function placeAt(page: Page, word: string, select = false) {
	const at = (await text(page)).indexOf(word);
	expect(at).toBeGreaterThanOrEqual(0);
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+Home');
	for (let i = 0; i < at; i++) await page.keyboard.press('ArrowRight');
	if (select) for (let i = 0; i < word.length; i++) await page.keyboard.press('Shift+ArrowRight');
}
/** The screen point over the middle of the first rendered `word` in the editor. */
const pointAt = (page: Page, word: string) =>
	page.locator('.cm-content').evaluate((el, w) => {
		const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
		for (let n = walker.nextNode(); n; n = walker.nextNode()) {
			const i = n.textContent!.indexOf(w);
			if (i < 0) continue;
			const r = document.createRange();
			r.setStart(n, i);
			r.setEnd(n, i + w.length);
			const b = r.getBoundingClientRect();
			return { x: b.x + b.width / 2, y: b.y + b.height / 2 };
		}
		throw new Error(`${w} not found`);
	}, word);

test('find and replace inside the editor, with Escape to close', async ({ page }) => {
	await open(page);
	await type(page, 'SELECT a, a AS b FROM t WHERE a > 1');
	await page.keyboard.press('ControlOrMeta+f');
	const find = page.locator('.cm-search input[name=search]');
	await expect(find).toBeFocused();
	await find.fill('a');
	await page.locator('.cm-search input[name=word]').check(); // whole word
	await expect(page.locator('.cm-searchMatch')).toHaveCount(3);
	// Safari doesn't focus a checkbox you click, so Escape would go to the page: back to the field.
	await find.focus();
	await page.keyboard.press('Escape');
	await expect(page.locator('.cm-search')).toHaveCount(0);

	// ⌘⌥F opens with the replace box focused.
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+Alt+f');
	const replace = page.locator('.cm-search input[name=replace]');
	await expect(replace).toBeFocused();
	await page.locator('.cm-search input[name=search]').fill('a');
	await page.locator('.cm-search input[name=word]').check();
	await replace.fill('amount');
	await page.getByRole('button', { name: 'Replace all' }).click();
	expect(await text(page)).toBe('SELECT amount, amount AS b FROM t WHERE amount > 1');
});

test('⌘D adds the next occurrence; ⌘⇧L selects all; typing edits every one', async ({ page }) => {
	await open(page);
	await type(page, 'SELECT qty, qty * 2, qty + 1 FROM t');
	await placeAt(page, 'qty');
	await page.keyboard.press('ControlOrMeta+d'); // selects the word under the cursor
	await page.keyboard.press('ControlOrMeta+d'); // adds the second
	await page.keyboard.insertText('n');
	expect(await text(page)).toBe('SELECT n, n * 2, qty + 1 FROM t');

	await placeAt(page, 'n', true);
	await page.keyboard.press('ControlOrMeta+Shift+l');
	await page.keyboard.insertText('units');
	expect(await text(page)).toBe('SELECT units, units * 2, qty + 1 FROM t');
	// Escape goes back to one cursor (the first Escape closes any open suggestion list).
	await page.keyboard.press('Escape');
	await page.keyboard.press('Escape');
	await page.keyboard.insertText('!');
	expect((await text(page)).match(/!/g)).toHaveLength(1);
});

test('multiple cursors: add one below, and Alt+click adds one', async ({ page }) => {
	await open(page);
	await type(page, 'a\nb\nc');
	await placeAt(page, 'a');
	await page.keyboard.press('ControlOrMeta+Alt+ArrowDown');
	await page.keyboard.insertText('-- ');
	expect(await text(page)).toBe('-- a\n-- b\nc');

	await placeAt(page, 'a');
	const c = page.locator('.cm-line').nth(2);
	const box = (await c.boundingBox())!;
	await page.keyboard.down('Alt');
	await page.mouse.click(box.x + 2, box.y + box.height / 2);
	await page.keyboard.up('Alt');
	await page.keyboard.insertText('x');
	const lines = (await text(page)).split('\n');
	expect(lines[0]).toContain('x');
	expect(lines[2]).toContain('x');
});

test('Format SQL is one change that one undo reverts; bad SQL explains itself', async ({ page }) => {
	await open(page);
	const messy = 'select payment_method, count(*) from orders group by payment_method';
	await type(page, messy);
	await page.keyboard.press('Shift+Alt+f');
	await expect.poll(() => text(page)).toContain('SELECT\n    payment_method,\n    COUNT(*)\nFROM\n    orders');
	await page.keyboard.press('ControlOrMeta+z');
	expect(await text(page)).toBe(messy);

	// The toolbar button does the same.
	await page.locator('[data-format]').click();
	await expect.poll(() => text(page)).toContain('GROUP BY\n    payment_method');

	await type(page, 'select (');
	await page.locator('[data-format]').click();
	await expect(page.locator('.enote')).toContainText("Couldn't format");
	expect(await text(page)).toBe('select (');
});

test('with text selected, Run runs only the selection; Submit always grades the whole query', async ({
	page
}) => {
	await open(page);
	await waitReady(page);
	await type(page, `-- scratch\nSELECT 41 + 1 AS answer;\n${problem.solution}`);
	await placeAt(page, 'SELECT 41 + 1 AS answer', true);
	const run = page.locator('.actions .run');
	await expect(run).toHaveText(/Run selection/);
	await run.click();
	await expect(page.locator('[data-ran-selection]')).toContainText('Ran the selection (line 2)');
	await expect(page.locator('.out')).toContainText('42');
	await expect(page.locator('[data-match]')).toHaveCount(0);

	// An error in the selection points at the editor's line, not the selection's.
	await type(page, 'SELECT 1;\n\nSELECT nope FROM orders;');
	await placeAt(page, 'SELECT nope FROM orders', true);
	await run.click();
	await expect(page.locator('[data-run="error"]')).toContainText('line 3');
	await expect(page.locator('.cm-errorLine')).toHaveCount(1);

	// Submit ignores the selection.
	await type(page, problem.solution);
	await placeAt(page, 'SELECT', true);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator('[data-verdict="accepted"]')).toBeVisible({ timeout: 20_000 });

	// Nothing selected: Run checks the whole query against the example again.
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+End');
	await expect(run).toHaveText(/^\s*Run\s/);
	await run.click();
	await expect(page.locator('[data-match]')).toHaveAttribute('data-match', 'true');
});

test('hover help for a column, and a function suggestion with placeholders', async ({ page }) => {
	await open(page);
	const col = table.columns[table.columns.length - 1];
	await type(page, `SELECT ${col.name} FROM ${table.name}`);
	const pt = await pointAt(page, col.name);
	await page.mouse.move(pt.x, pt.y);
	await expect(page.locator('.cm-sqlHover--column')).toContainText(`${table.name}.${col.name}`);

	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.type('SELECT coalesc');
	await expect(page.locator('.cm-tooltip-autocomplete')).toContainText('COALESCE');
	await page.waitForTimeout(150); // CodeMirror ignores Enter for 75 ms after the list opens
	await page.keyboard.press('Enter');
	await page.keyboard.insertText(col.name);
	await page.keyboard.press('Tab');
	await page.keyboard.insertText('-1');
	expect(await text(page)).toBe(`SELECT COALESCE(${col.name}, -1)`);
});

test('clicking a table or column name inserts it at the cursor', async ({ page }) => {
	await open(page);
	await type(page, 'SELECT  FROM ');
	await placeAt(page, ' FROM');
	await page.locator('.ins', { hasText: table.columns[0].name }).first().click();
	await page.keyboard.press('ControlOrMeta+End');
	await page.locator('.name.ins', { hasText: table.name }).first().click();
	expect(await text(page)).toBe(`SELECT ${table.columns[0].name} FROM ${table.name}`);
	await expect(page.locator('.cm-content')).toBeFocused();
});

test('word wrap toggles with Alt+Z and the button, and is remembered', async ({ page }) => {
	await open(page);
	await type(page, `SELECT ${'very_long_column_name, '.repeat(20)}1`);
	const wrapped = () => page.locator('.cm-content').evaluate((el) => el.classList.contains('cm-lineWrapping'));
	expect(await wrapped()).toBe(false);
	await page.keyboard.press('Alt+z');
	await expect.poll(wrapped).toBe(true);
	await expect(page.locator('[data-wrap]')).toHaveAttribute('aria-pressed', 'true');
	await page.reload();
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect.poll(wrapped).toBe(true);
	await page.locator('[data-wrap]').click();
	await expect.poll(wrapped).toBe(false);
});

test('the shortcuts sheet lists Run, Submit and the editing keys, and closes with Escape', async ({ page }) => {
	await open(page);
	await page.locator('[data-shortcuts-open]').click();
	const sheet = page.getByRole('dialog', { name: 'Keyboard shortcuts' });
	await expect(sheet).toBeVisible();
	await expect(sheet).toContainText('Run on the example');
	await expect(sheet).toContainText('Find and replace');
	await expect(sheet).toContainText('Format SQL');
	const mac = await page.evaluate(() => /Mac/.test(navigator.platform));
	await expect(sheet.locator('kbd').first()).toHaveText(mac ? '⌘↵' : 'Ctrl+↵');
	await page.keyboard.press('Escape');
	await expect(sheet).toBeHidden();
});

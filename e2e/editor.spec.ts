// Chunk 6: the editor and Run against the real engine in the browser.
import { readFileSync, readdirSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem } from '../src/lib/problems/types';

const SLUG = 'delivered-revenue-by-payment-method';
const DIR = 'problems/0001-delivered-revenue-by-payment-method';
const problem = JSON.parse(
	readFileSync(`static/data/problems/${SLUG}.json`, 'utf8')
) as CompiledProblem;
const trap = readFileSync(`${DIR}/traps/${readdirSync(`${DIR}/traps`).sort()[0]}`, 'utf8');

// The first boot downloads ~16 MB and runs initdb; give it room on a slow CI runner.
const ENGINE_READY_MS = 60_000;
test.describe.configure({ timeout: 90_000 });

async function open(page: Page, slug = SLUG) {
	await page.goto(`problems/${slug}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
}

async function waitReady(page: Page) {
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', {
		timeout: ENGINE_READY_MS
	});
}

/** Replaces the editor's text (insertText avoids auto-closed brackets and completions). */
async function type(page: Page, sql: string) {
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+a');
	// Firefox's driver rejects insertText(''), so an empty editor is a Backspace over the selection.
	if (sql) await page.keyboard.insertText(sql);
	else await page.keyboard.press('Backspace');
}

const output = (page: Page) => page.locator('.out');

test('the engine starts loading when the page opens and reports ready', async ({ page }) => {
	await open(page);
	await waitReady(page);
	await expect(page.locator('[data-engine]')).toContainText(/PostgreSQL \d+/);
});

test('a correct query matches the example; a wrong one does not', async ({ page }) => {
	await open(page);
	await type(page, problem.solution);
	await page.getByRole('button', { name: 'Run', exact: true }).click();
	const verdict = output(page).locator('[data-match]');
	await expect(verdict).toHaveAttribute('data-match', 'true', { timeout: ENGINE_READY_MS });
	await expect(verdict).toContainText('Matches the expected output');
	const table = page.getByRole('region', { name: 'Your output' });
	await expect(table.locator('thead th')).toHaveText(problem.tests[0].expected.columns.map((c) => c.name));
	await expect(table.locator('tbody tr')).toHaveCount(problem.tests[0].expected.rows.length);
	await expect(output(page).locator('.meta')).toContainText("Ran on the example's data");
	// The row count and the time sit in the results tab bar (chunk 21b), not under the table.
	const n = problem.tests[0].expected.rows.length;
	await expect(page.locator('[data-run-stat]')).toHaveText(new RegExp(`^${n} rows? · [\\d.,]+ ms$`));
	await expect(output(page).locator('.rt .foot')).toHaveCount(0);

	// A trap (a known wrong answer) runs fine but doesn't match.
	await type(page, trap);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(verdict).toHaveAttribute('data-match', 'false');
	await expect(verdict).toContainText("Doesn't match the example");
});

test('errors show the Postgres message, line and column, and mark the line', async ({ page }) => {
	await open(page);
	await waitReady(page);
	await type(page, 'SELECT payment_method,\n       COUNT(*)\nFROM nope\nGROUP BY 1');
	await page.keyboard.press('ControlOrMeta+Enter');
	const box = output(page).locator('[data-run="error"]');
	await expect(box).toContainText('relation "nope" does not exist');
	await expect(box).toContainText('line 3, column 6');
	await expect(page.locator('.cm-errorLine')).toHaveCount(1);
	await expect(page.locator('.cm-errorLine')).toContainText('FROM nope');
	// Editing clears the mark.
	await page.keyboard.insertText(' ');
	await expect(page.locator('.cm-errorLine')).toHaveCount(0);
});

test('only SELECT queries run, and nothing can change the data', async ({ page }) => {
	await open(page);
	await type(page, '-- tidy up\nDELETE FROM orders');
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-run="invalid"]')).toContainText('Only SELECT queries');

	await type(page, '');
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-run="invalid"]')).toContainText('Write a query first');

	// A data-modifying CTE gets past the first-keyword check but not the read-only cursor.
	await type(page, 'WITH d AS (DELETE FROM orders RETURNING *) SELECT count(*) FROM d');
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-run="error"]')).toBeVisible({ timeout: ENGINE_READY_MS });
	await type(page, problem.solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-match]')).toHaveAttribute('data-match', 'true');
});

test('a runaway query times out, the engine restarts, and the next run works', async ({ page }) => {
	await open(page);
	await waitReady(page);
	await type(page, 'SELECT count(*) FROM generate_series(1, 10000000000)');
	const started = Date.now();
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-run="timeout"]')).toContainText('Stopped after 3 s', {
		timeout: 15_000
	});
	expect(Date.now() - started).toBeGreaterThanOrEqual(2900);
	// The replacement boots from the data directory this tab already holds.
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-boot', 'restart', { timeout: 15_000 });

	await type(page, problem.solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-match]')).toHaveAttribute('data-match', 'true', {
		timeout: 15_000
	});
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready');
});

test('autocomplete offers this problem’s columns, through aliases too', async ({ page }) => {
	await open(page);
	const popup = page.locator('.cm-tooltip-autocomplete');
	await type(page, 'SELECT payment_me');
	await page.keyboard.press('Control+Space');
	await expect(popup).toContainText('payment_method');

	await page.keyboard.press('Escape');
	await type(page, 'SELECT o.amo FROM orders o');
	await page.keyboard.press('Home');
	for (let i = 0; i < 'SELECT o.amo'.length; i++) await page.keyboard.press('ArrowRight');
	await page.keyboard.press('Control+Space');
	await expect(popup).toContainText('amount');
	await expect(popup).not.toContainText('FRAME_ROW');
});

test('font size persists and Reset restores the starter after a confirm', async ({ page }) => {
	await open(page);
	const size = page.locator('.font .size');
	const before = Number((await size.textContent())!.replace('px', ''));
	await page.getByRole('button', { name: 'Larger text' }).click();
	await expect(size).toHaveText(`${before + 1}px`);
	await page.reload();
	await expect(size).toHaveText(`${before + 1}px`);
	await expect(page.locator('.cm-editor')).toHaveCSS('font-size', `${before + 1}px`);

	await type(page, 'SELECT 1');
	const reset = page.locator('button.reset');
	await reset.click();
	await expect(reset).toHaveText('Click again to reset');
	await expect(page.locator('.cm-content')).toContainText('SELECT 1');
	await reset.click();
	await expect(page.locator('.cm-content')).toContainText(problem.starter.split('\n')[0]);
});

test('moving to the next problem loads its tables into the engine', async ({ page }) => {
	await open(page);
	await waitReady(page);
	await page.getByRole('link', { name: 'Next' }).click();
	await expect(page).toHaveURL(/top-two-products-per-category/);
	const next = JSON.parse(
		readFileSync('static/data/problems/top-two-products-per-category.json', 'utf8')
	) as CompiledProblem;
	await type(page, next.solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-match]')).toHaveAttribute('data-match', 'true', {
		timeout: ENGINE_READY_MS
	});
});

test('the clean data directory is cached, and the next visit boots from it', async ({ page }) => {
	// Playwright's WebKit empties Cache Storage on every reload (a 5-byte entry is gone too), which
	// real Safari doesn't do, so this can only be checked in Chrome and Firefox.
	test.skip(test.info().project.name === 'webkit', "Playwright's WebKit doesn't keep Cache Storage across reloads");
	await open(page);
	await waitReady(page);
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-boot', 'initdb');
	await expect
		.poll(() =>
			page.evaluate(async () => {
				const cache = await caches.open('sql-atlas:v1:engine');
				return (await cache.keys()).map((r) => new URL(r.url).pathname);
			})
		)
		.toEqual([expect.stringMatching(/^\/sql-atlas-engine\/datadir-pglite-[\d.]+\.tar\.gz$/)]);

	await page.reload();
	await waitReady(page);
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-boot', 'cache');
	await type(page, problem.solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-match]')).toHaveAttribute('data-match', 'true');
});

test('brackets and quotes auto-close and wrap any selection, Select All included', async ({ page }) => {
	await open(page);
	const text = () =>
		page.locator('.cm-line').evaluateAll((ls) => ls.map((l) => l.textContent).join('\n'));
	const sql = 'SELECT a, b\nFROM t\nWHERE x > 1';

	// Select All + Shift+9 lost the whole query before the fix (Chrome and Edge, 2026-12-05).
	await type(page, sql);
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.press('Shift+Digit9');
	await expect.poll(text).toBe(`(${sql})`);

	for (const [key, open, close] of [
		['Shift+Quote', '"', '"'],
		['Quote', "'", "'"],
		['BracketLeft', '[', ']']
	] as const) {
		await type(page, sql);
		await page.keyboard.press('ControlOrMeta+a');
		await page.keyboard.press(key);
		await expect.poll(text, key).toBe(`${open}${sql}${close}`);
	}

	// Typing a letter over a multi-line Select All leaves just that letter (no stray line), and
	// completion still opens.
	await type(page, sql);
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.press('KeyS');
	await expect.poll(text).toBe('s');
	await expect(page.locator('.cm-tooltip-autocomplete')).toBeVisible();
	await page.keyboard.press('Escape');

	// Part of a line.
	await type(page, 'SELECT a + b FROM t');
	await page.keyboard.press('Home');
	for (let i = 0; i < 7; i++) await page.keyboard.press('ArrowRight');
	for (let i = 0; i < 5; i++) await page.keyboard.press('Shift+ArrowRight');
	await page.keyboard.press('Shift+Digit9');
	await expect.poll(text).toBe('SELECT (a + b) FROM t');

	// No selection: auto-close, type over the closing bracket, Backspace removes the pair.
	await type(page, 'SELECT count');
	await page.keyboard.press('Shift+Digit9');
	await expect.poll(text).toBe('SELECT count()');
	await page.keyboard.type('*)');
	await expect.poll(text).toBe('SELECT count(*)');
	await type(page, 'SELECT ');
	await page.keyboard.press('Shift+Digit9');
	await page.keyboard.press('Backspace');
	await expect.poll(text).toBe('SELECT ');

	await expect(page.locator('.cm-content')).toHaveAttribute('data-gramm', 'false');
});

test('the current-line tint never covers a selection', async ({ page }) => {
	// The tint sits above the selection layer, so on a selected line it washed the selection
	// out (Yaksh, 2026-12-06). A bare cursor's line is tinted; a line with a selection is not.
	await open(page);
	await type(page, 'SELECT order_id\nFROM orders');
	const tinted = page.locator('.cm-activeLine');
	await expect(tinted).toHaveCount(1);
	await expect(tinted).toHaveText('FROM orders');

	await page.keyboard.press('Shift+ArrowLeft'); // one character selected on the line
	await expect(tinted).toHaveCount(0);
	await expect(page.locator('.cm-selectionBackground').first()).toBeVisible();

	await page.keyboard.press('ArrowRight'); // collapsed again: the tint comes back
	await expect(tinted).toHaveCount(1);
});

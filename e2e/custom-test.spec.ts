// Chunk 12b: custom tests. The solver writes their own rows (INSERT … VALUES), and Run shows
// their output beside the reference solution's output on the same rows. Nothing hidden is
// checked; Submit and the solved status never see it.
import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem } from '../src/lib/problems/types';

const SLUG = 'delivered-revenue-by-payment-method';
const problem = JSON.parse(readFileSync(`static/data/problems/${SLUG}.json`, 'utf8')) as CompiledProblem;

const ENGINE_READY_MS = 60_000;
test.describe.configure({ timeout: 90_000 });

const main = (page: Page) => page.locator('#pane-editor .cm-content');
const customEditor = (page: Page) => page.locator('[data-custom-editor] .cm-content');
const output = (page: Page) => page.locator('#rpanel-output');
const tab = (page: Page, name: string) => page.getByRole('tab', { name, exact: true });

async function open(page: Page) {
	await page.goto(`problems/${SLUG}/`);
	await expect(main(page)).toBeVisible();
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', {
		timeout: ENGINE_READY_MS
	});
}

/** Replaces an editor's text (insertText avoids auto-closed brackets and completions). */
async function fill(page: Page, editor: ReturnType<typeof main>, text: string) {
	await editor.focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+a');
	if (text) await page.keyboard.insertText(text);
	else await page.keyboard.press('Backspace');
}

async function createCustom(page: Page) {
	await tab(page, 'Custom test').click();
	await page.locator('[data-custom-create]').click();
	await expect(customEditor(page)).toContainText('INSERT INTO orders VALUES');
}

/** Runs on the custom test from its tab and waits for the new output. */
async function runOnCustom(page: Page) {
	const before = await page.locator('[data-announce]').textContent();
	await page.locator('[data-custom-run]').click();
	await expect(page.locator('[data-announce]')).not.toHaveText(before ?? '', { timeout: 20_000 });
}

const ONE_ORDER = "INSERT INTO orders VALUES (1, 1, 'delivered', 'card', 10.00, '2024-03-01 09:00:00');\n";

test('create, run beside the reference, edit, survive a reload, delete', async ({ page }) => {
	await open(page);
	await fill(page, main(page), problem.solution);

	// None yet: the tab explains and offers to create one from the example.
	await tab(page, 'Custom test').click();
	await expect(page.locator('#rpanel-custom')).toContainText('never counts toward Submit');
	await page.locator('[data-custom-create]').click();
	await expect(customEditor(page)).toContainText('INSERT INTO orders VALUES');
	await expect(customEditor(page)).not.toContainText('-- name:');
	// Creating one points Run at it.
	await expect(page.locator('[data-custom-target]')).toHaveAttribute('data-custom-target', 'custom');

	// Run on it: the example's rows, so the reference agrees with the reference.
	await runOnCustom(page);
	await expect(tab(page, 'Output')).toHaveAttribute('aria-selected', 'true');
	await expect(output(page).locator('[data-run-on="custom"]')).toBeVisible();
	await expect(output(page).locator('[data-match="true"]')).toContainText('reference solution');
	await expect(page.getByRole('region', { name: 'Your output on the custom test' })).toBeVisible();
	await expect(page.getByRole('region', { name: 'Reference solution output on the custom test' })).toBeVisible();

	// Edit the rows: one delivered order. Mod-Enter in the main editor now runs on the custom test.
	await tab(page, 'Custom test').click();
	await fill(page, customEditor(page), ONE_ORDER);
	await fill(page, main(page), "SELECT 'card' AS payment_method, 2 AS orders, 10.00 AS revenue");
	await page.keyboard.press('ControlOrMeta+Enter');
	const reference = page.getByRole('region', { name: 'Reference solution output on the custom test' });
	await expect(output(page).locator('[data-match="false"]')).toBeVisible({ timeout: 20_000 });
	await expect(reference.locator('tbody tr')).toHaveCount(1);
	await expect(reference).toContainText('10.00');

	// The same query on the example is a plain Run there again.
	await output(page).getByRole('button', { name: 'Back to the example' }).click();
	await expect(output(page).locator('[data-run-on]')).toHaveCount(0);
	await expect(output(page).locator('[data-match="false"]')).toContainText('the example', { timeout: 20_000 });

	// Kept across a reload.
	await page.waitForTimeout(600); // the save is debounced
	await page.reload();
	await expect(main(page)).toBeVisible();
	await tab(page, 'Custom test').click();
	await expect(customEditor(page)).toHaveText(ONE_ORDER.trim());
	await expect(page.locator('.rtab .dot')).toBeVisible();

	// Reset back to the example's rows (two clicks), then delete (two clicks).
	await page.locator('[data-custom-reset]').click();
	await page.locator('[data-custom-reset]').click();
	await expect(customEditor(page)).toContainText("(1000, 1, 'delivered'");
	await page.locator('[data-custom-delete]').click();
	await expect(page.locator('[data-custom-delete]')).toHaveText('Click again to delete');
	await page.locator('[data-custom-delete]').click();
	await expect(page.locator('[data-custom-create]')).toBeFocused();
	await expect(page.locator('.rtab .dot')).toHaveCount(0);
	expect(await page.evaluate(() => localStorage.getItem(`sql-atlas:v1:custom:delivered-revenue-by-payment-method`))).toBeNull();
});

test('rows that are not plain INSERTs, or that Postgres rejects, are shown where they are edited', async ({ page }) => {
	await open(page);
	await fill(page, main(page), problem.solution);
	await createCustom(page);

	await fill(page, customEditor(page), 'UPDATE orders SET amount = 0;');
	await runOnCustom(page);
	await expect(tab(page, 'Custom test')).toHaveAttribute('aria-selected', 'true');
	await expect(page.locator('[data-custom-error]')).toContainText('Only INSERT INTO … VALUES statements');
	await expect(page.locator('[data-custom-error]')).toContainText('line 1, column 1');

	await fill(page, customEditor(page), "INSERT INTO orders VALUES (1, 1, 'delivered', 'card', 10.00, now());");
	await runOnCustom(page);
	await expect(page.locator('[data-custom-error]')).toContainText(`"now" isn't a plain value`);

	// Postgres checks the values: February 30th.
	await fill(page, customEditor(page), "-- one bad date\nINSERT INTO orders VALUES (1, 1, 'delivered', 'card', 10.00, '2024-02-30 09:00:00');");
	await runOnCustom(page);
	await expect(page.locator('[data-custom-error]')).toContainText('out of range');
	await expect(page.locator('[data-custom-error]')).toContainText('line 2');
	// Editing clears the error.
	await customEditor(page).press('End');
	await page.keyboard.type(' ');
	await expect(page.locator('[data-custom-error]')).toHaveCount(0);
});

test('a runaway query restarts the engine, and the custom rows are loaded again', async ({ page }) => {
	await open(page);
	await createCustom(page);
	await fill(page, customEditor(page), ONE_ORDER);
	await fill(page, main(page), 'SELECT count(*) FROM generate_series(1, 10000000000)');
	await tab(page, 'Custom test').click();
	await runOnCustom(page);
	await expect(output(page).locator('[data-run="timeout"]')).toContainText('Stopped after 3 s', { timeout: 15_000 });
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-boot', 'restart', { timeout: 15_000 });

	await fill(page, main(page), problem.solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-match="true"]')).toContainText('reference solution', { timeout: 20_000 });
	const mine = page.getByRole('region', { name: 'Your output on the custom test' });
	await expect(mine.locator('tbody tr')).toHaveCount(1);
});

test('custom tests never touch Submit or the solved status', async ({ page }) => {
	await open(page);
	await createCustom(page);
	await fill(page, customEditor(page), ONE_ORDER);
	// The reference on the custom test matches, but nothing is solved.
	await fill(page, main(page), problem.solution);
	await tab(page, 'Custom test').click();
	await runOnCustom(page);
	await expect(output(page).locator('[data-match="true"]')).toBeVisible();
	await expect(page.locator('[data-status]')).toHaveAttribute('data-status', 'attempted');

	// Submit with Run still pointed at the custom test checks the real tests, all of them.
	await page.getByRole('button', { name: /^Submit/ }).click();
	const verdict = page.locator('[data-verdict]');
	await expect(verdict).toHaveAttribute('data-verdict', 'accepted', { timeout: 20_000 });
	await expect(verdict).toContainText(`All ${problem.tests.length} tests passed`);

	// A wrong query that happens to match on the custom rows is still wrong on Submit.
	await fill(page, main(page), "SELECT 'card' AS payment_method, 1::bigint AS orders, 10.00 AS revenue");
	await tab(page, 'Custom test').click();
	await runOnCustom(page);
	await expect(output(page).locator('[data-match="true"]')).toBeVisible();
	await page.getByRole('button', { name: /^Submit/ }).click();
	await expect(page.locator('[data-submission="2"] [data-verdict]')).toHaveAttribute('data-verdict', 'wrong', {
		timeout: 20_000
	});
});
